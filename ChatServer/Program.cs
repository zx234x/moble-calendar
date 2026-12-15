using System.Net;
using System.Net.Sockets;
using System.Text;
using MySql.Data.MySqlClient;

namespace ChatServer
{
    internal class Program
    {
        // MySQL 연결 정보
        private const string DbConnectionString =
            "Server=192.168.0.23;" +
            "Port=3306;" +
            "Database=teamproject;" +
            "Uid=root;" +
            "Pwd=1111;";

        // 접속한 사용자 정보
        private sealed class ClientInfo
        {
            public TcpClient Client { get; set; } = null!;

            public int SharedCalendarId { get; set; }

            public int UserId { get; set; }

            public string UserName { get; set; } = "";
        }

        // 현재 접속 중인 사용자들
        private static readonly List<ClientInfo> clients = new List<ClientInfo>();


        private static readonly object clientsLock = new object();

        // 서버 시작
        static async Task Main(string[] args)
        {
            const int port = 5000;


            TcpListener server = new TcpListener(IPAddress.Any,port);
            server.Start();
            Console.WriteLine("================================");
            Console.WriteLine(" 공유 캘린더 채팅 서버 실행");
            Console.WriteLine($" 포트 번호 : {port}");
            Console.WriteLine(" 사용자 접속 대기 중...");
            Console.WriteLine("================================");
            while (true)
            {
                TcpClient client = await server.AcceptTcpClientAsync();
                Console.WriteLine("새 클라이언트 연결");
                _ = HandleClientAsync(
                    client);
            }
        }

        // 클라이언트 한 명 처리
        private static async Task HandleClientAsync(TcpClient client)
        {
            NetworkStream stream = client.GetStream();

            byte[] buffer = new byte[4096];
            ClientInfo? clientInfo = null;
            StringBuilder receiveBuffer = new StringBuilder();

            try
            {
                while (true)
                {
                    int received = await stream.ReadAsync(buffer,0,buffer.Length);
                    if (received == 0)
                        break;
                    string receivedText = Encoding.UTF8.GetString(buffer,0,received);

                    receiveBuffer.Append(receivedText);

                    // \n 기준으로 명령 분리

                    while (true)
                    {
                        string currentText = receiveBuffer.ToString();

                        int newLineIndex = currentText.IndexOf('\n');

                        if (newLineIndex < 0)
                            break;

                        string line = currentText.Substring(0, newLineIndex).TrimEnd('\r');

                        receiveBuffer.Remove(0, newLineIndex + 1);

                        if (string.IsNullOrWhiteSpace(line))
                        {
                            continue;
                        }

                        Console.WriteLine($"수신 : {line}");

                        // JOIN
                        if (line.StartsWith("JOIN|"))
                        {
                            string[] parts = line.Split('|', 4);

                            if (parts.Length < 4)
                                continue;

                            if (!int.TryParse(parts[1], out int sharedCalendarId))
                            {
                                continue;
                            }


                            if (!int.TryParse(parts[2],out int userId))
                            {
                                continue;
                            }


                            string userName = parts[3].Trim();


                            if (string.IsNullOrWhiteSpace(userName))
                            {
                                userName =$"사용자 {userId}";
                            }

                            clientInfo = new ClientInfo
                            {
                                Client = client,

                                SharedCalendarId = sharedCalendarId,

                                UserId = userId,    

                                UserName = userName
                            };

                            lock (clientsLock)
                            {
                                clients.Add(clientInfo);
                            }


                            Console.WriteLine($"{userName} 입장 " + $"/ 공유방 {sharedCalendarId} " + $"/ 방 접속자 " + $"{GetRoomClientCount(sharedCalendarId)}명");
                            continue;
                        }
  
                        // MSG
                        if (line.StartsWith("MSG|"))
                        {
                            string[] parts = line.Split('|',4);

                            if (parts.Length < 4)
                                continue;

                            if (!int.TryParse(parts[1], out int sharedCalendarId))
                            {
                                continue;
                            }

                            if (!int.TryParse(parts[2], out int userId))
                            {
                                continue;
                            }

                            string message = parts[3];

                            // JOIN 전이면 메시지 무시
                            if (clientInfo == null)
                                continue;

                            // JOIN한 방과 메시지의 방이 다르면 무시
                            if (clientInfo.SharedCalendarId != sharedCalendarId)
                            {
                                continue;
                            }

                            // 사용자 ID가 다르면 무시
                            if (clientInfo.UserId != userId)
                            {
                                continue;
                            }

                            Console.WriteLine($"방 {sharedCalendarId} " + $"/ {clientInfo.UserName} : {message}");

                            // DB에 채팅 기록 저장                         
                            bool saved = await SaveChatMessageAsync(sharedCalendarId,userId,message);

                            // DB 저장에 실패하면 메시지를 전송하지 않도록 처리
                            // 기록과 실시간 채팅이 서로 달라지는 것을 방지
                            if (!saved)
                            {
                                Console.WriteLine("DB 저장 실패로 메시지 전송을 취소했습니다.");
                                continue;
                            }
                     
                            // 같은 공유 캘린더 방에만 실시간 전송                       
                            await BroadcastToRoomAsync(sharedCalendarId,clientInfo.UserName,message);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"클라이언트 오류 : {ex.Message}");
            }
            finally
            {
                if (clientInfo != null)
                {
                    lock (clientsLock)
                    {
                        clients.Remove(clientInfo);
                    }
                    Console.WriteLine($"{clientInfo.UserName} 연결 종료 " + $"/ 공유방 {clientInfo.SharedCalendarId} " + $"/ 남은 접속자 " + $"{GetRoomClientCount(clientInfo.SharedCalendarId)}명");
                }
                try
                {
                    client.Close();
                }
                catch
                {
                }
            }
        }

        // 채팅 메시지 DB 저장
        private static async Task<bool> SaveChatMessageAsync(int sharedCalendarId,int senderUserId,string message)
        {
            try
            {
                using var connection = new MySqlConnection(DbConnectionString);

                await connection.OpenAsync();

                const string sql = @"
                    INSERT INTO shared_calendar_chat
                    (
                        shared_calendar_id,
                        sender_user_id,
                        message
                    )
                    VALUES
                    (
                        @shared_calendar_id,
                        @sender_user_id,
                        @message
                    )";


                using var command = new MySqlCommand( sql, connection);

                command.Parameters.AddWithValue("@shared_calendar_id",sharedCalendarId);
                command.Parameters.AddWithValue("@sender_user_id",senderUserId);
                command.Parameters.AddWithValue("@message",message);
                await command.ExecuteNonQueryAsync();
                Console.WriteLine($"채팅 DB 저장 완료 / 방 {sharedCalendarId} / 사용자 {senderUserId}");
                return true;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"채팅 DB 저장 오류 : {ex.Message}");
                return false;
            }
        }

        // 같은 공유 캘린더 방에만 메시지 전송
        private static async Task BroadcastToRoomAsync(int sharedCalendarId,string senderName,string message)
        {
            string currentTime = DateTime.Now.ToString("HH:mm");        
            string sendMessage = $"{senderName} : {message}  [{currentTime}]" + Environment.NewLine;
            byte[] data = Encoding.UTF8.GetBytes(sendMessage);
            List<ClientInfo> roomClients;
            lock (clientsLock)
            {
                roomClients = clients
                        .Where(
                            c => c.SharedCalendarId == sharedCalendarId)
                        .ToList();
            }

            foreach (ClientInfo clientInfo in roomClients)
            {
                try
                {
                    if (!clientInfo.Client.Connected)
                        continue;
                    NetworkStream stream = clientInfo.Client.GetStream();
                    await stream.WriteAsync(data,0,data.Length);
                }
                catch
                {
                }
            }
        }

        // 특정 공유방 접속자 수

        private static int GetRoomClientCount(int sharedCalendarId)
        {
            lock (clientsLock)
            {
                return clients.Count(c => c.SharedCalendarId == sharedCalendarId);
            }
        }
    }
}