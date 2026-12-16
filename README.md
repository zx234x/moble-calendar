📌 프로젝트 개요

**모블 캘린더**는 C# Windows Forms와 MySQL로 만든 일정 관리 프로그램입니다. 개인 일정뿐 아니라 다이어리, 플래너, 시간표, D-day를 한 프로그램에서 관리하고, 초대 코드로 다른 사용자와 **공유 캘린더**를 만들어 일정과 채팅을 함께 나눌 수 있습니다.

회원가입·로그인 후 월간 달력에서 일정을 등록·수정·검색하며, 공공데이터포털 특일 정보 API로 공휴일을 달력에 표시합니다. 공유 캘린더 초대는 이메일로 보내고, 채팅은 별도의 TCP 채팅 서버를 통해 같은 캘린더 참여자에게 실시간으로 전달됩니다.

## 🎥 시연 영상 및 화면

[![시연 영상](https://img.youtube.com/vi/ZzcUV3LCKXo/hqdefault.jpg)](https://youtu.be/ZzcUV3LCKXo)

▶ 시연 영상: https://youtu.be/ZzcUV3LCKXo

| 화면 | 소개 |
|------|------|
| 로그인·회원가입 | 계정 생성과 로그인, 로그인 정보 기억 |
| 메인(월간 달력) | 일정 표시, 공휴일, 카테고리 색상, 탭 전환 |
| 일정 등록·목록 | 일정 추가·수정·삭제, 날짜별 일정 목록, 검색 |
| 다이어리·플래너 | 날짜별 일기와 시간대별 계획 |
| 시간표 | 수업 시간표 등록 |
| 공유 캘린더·채팅 | 초대 코드 참여, 공유 일정, 실시간 채팅 |
| 마이페이지 | 회원 정보 수정, 회원 탈퇴 |

---

## ⚙️ 주요 기능

### 회원 관리

| 기능 | 설명 |
|------|------|
| **회원가입** | 아이디·비밀번호·이름 등 입력 후 DB 저장 |
| **로그인** | DB 계정 확인, 로그인 정보 기억(설정 파일) |
| **마이페이지** | 회원 정보 확인·수정 |
| **회원 탈퇴** | 확인 후 계정 삭제 |

### 개인 일정 관리

| 기능 | 설명 |
|------|------|
| **월간 달력** | 사용자 지정 렌더러로 날짜 칸에 일정·공휴일 표시 |
| **일정 등록·수정·삭제** | 제목·날짜·시간·카테고리 지정 |
| **카테고리** | 사용자 카테고리 추가·편집, 카테고리별 색상 |
| **일정 검색** | 키워드로 일정 검색 후 결과 목록 표시 |
| **공휴일 표시** | 공공데이터포털 특일 정보 API 조회 |
| **탭 저장** | 사용자가 연 탭 구성을 DB에 저장해 다음 로그인 때 복원 |

### 기록 도구

| 기능 | 설명 |
|------|------|
| **다이어리** | 날짜별 일기 작성·조회 |
| **플래너** | 시간대별 계획 작성 |
| **시간표** | 수업 시간표 등록과 표시 |
| **D-day** | D-day 추가, 설정, 알림 |
| **알람** | 일정 시간 알림 |

### 공유 캘린더

| 기능 | 설명 |
|------|------|
| **공유 캘린더 생성·참여** | 초대 코드로 캘린더에 참여 |
| **이메일 초대** | Gmail SMTP로 초대 코드 메일 발송 |
| **공유 일정** | 참여자 지정 일정 등록·수정, 공유 캘린더별 색상 |
| **실시간 채팅** | TCP 채팅 서버를 통한 캘린더별 채팅방, 메시지 DB 저장 |

---

## 🔄 화면 구성 및 데이터 흐름

```text
로그인 (Login) ── 회원가입 (Signup)
      ↓ 로그인 성공 → CurrentUser에 사용자 정보 저장
메인 화면 (mainForm)
 ├─ 달력 (CalendarControl) → 일정 등록/목록/검색 폼, 카테고리 관리
 ├─ 다이어리 (DiaryControl) · 플래너 (PlannerControl) · 시간표 (Timetable)
 ├─ D-day 설정 · 알람
 ├─ 공유 캘린더 (SharedCalendarEnter / SharecalendarManager)
 │     ├─ 이메일 초대 (emailSend)
 │     └─ 채팅 (ChatForm) ⇄ TCP ⇄ ChatServer ⇄ MySQL
 └─ 마이페이지 (Mypage) → 회원 탈퇴 (UserOut)

화면 → Services/*Repository → MySQL (teamproject)
```

### 주요 구현 방식

- **저장소 계층 분리**: 일정·다이어리·플래너·시간표·탭·공유 캘린더의 DB 작업을 `Services/*Repository` 클래스로 분리했습니다.
- **사용자 지정 달력 렌더링**: `CalendarMonthCellRenderer`에서 날짜 칸마다 일정·공휴일·색상을 직접 그립니다.
- **비동기 채팅 서버**: `ChatServer`는 `TcpListener`와 `async/await`로 여러 클라이언트를 받고, 같은 공유 캘린더 참여자에게만 메시지를 전달하며 DB에 저장합니다.
- **외부 API 연동**: `HttpClient`로 공휴일 XML을 받아 `XDocument`로 파싱합니다.

---

## 📁 프로젝트 구조

```text
moble-calendar/
├── teamproject.sql                    # MySQL 스키마 (사용자·일정·다이어리·공유 캘린더 등 14개 테이블)
├── calendar/                          # WinForms 클라이언트 (calendar4)
│   ├── Moble_Team_Project.sln
│   ├── calendar4.csproj               # .NET 6 Windows Forms 프로젝트 설정
│   ├── Program.cs                     # 로그인 화면으로 시작
│   ├── Login.cs / Signup.cs           # 로그인·회원가입
│   ├── mainForm.cs                    # 메인 화면, 탭 구성
│   ├── CalendarControl.cs             # 월간 달력
│   ├── DiaryControl.cs / PlannerControl.cs / Timetable.cs
│   ├── DdaySettingForm.cs / NewDdayForm.cs / AlarmManager.cs
│   ├── SharedCalendarEnter.cs / SharedCalendarScheduleEditorDialog.cs
│   ├── ChatForm.cs / emailSend.cs / Shareinvite.cs
│   ├── Mypage.cs / UserOut.cs / premium.cs
│   ├── CreateForm/                    # 일정 편집·목록, 검색, 카테고리, 공유 캘린더 관리
│   ├── Models/                        # 일정·다이어리·시간표·카테고리 모델
│   ├── Rendering/                     # 달력 날짜 칸 렌더러
│   ├── Repositories/                  # 카테고리·색상 저장
│   ├── Services/                      # DB 저장소, 공휴일, 테마, 요약
│   └── Properties/                    # 리소스
└── ChatServer/                        # TCP 채팅 서버 (.NET 6 콘솔)
    └── Program.cs
```

## 🛠️ 기술 스택

| 분류 | 기술 |
|------|------|
| **개발 언어** | C# |
| **프레임워크** | .NET 6 (`net6.0-windows`) |
| **GUI** | Windows Forms |
| **DB** | MySQL (`MySql.Data`, `MySqlConnector`) |
| **네트워크** | `TcpListener` / `TcpClient` 채팅 서버, `SmtpClient` 메일 |
| **외부 API** | 공공데이터포털 특일 정보(공휴일) API |
| **프로젝트 환경** | Visual Studio 솔루션 (`.sln`) |

---

## 🔧 환경 설정 및 실행

1. Windows에서 Visual Studio와 **.NET 데스크톱 개발** 구성 요소를 준비합니다.
2. MySQL에서 `teamproject.sql`을 실행해 `teamproject` DB를 만듭니다.
3. 아래 파일의 DB 접속 정보를 자신의 환경에 맞게 수정합니다.
   - `calendar/DBConnection.cs`, `calendar/DBHelper.cs`, `ChatServer/Program.cs`
4. 공휴일 표시와 이메일 초대를 쓰려면 비워 둔 키를 입력합니다.
   - `calendar/Services/HolidayService.cs`의 `ApiKey` (공공데이터포털 특일 정보 서비스 키)
   - `calendar/emailSend.cs`의 Gmail 앱 비밀번호
5. 채팅을 쓰려면 `ChatServer`를 먼저 실행합니다.
6. `calendar/Moble_Team_Project.sln`을 열고 `calendar4`를 시작 프로젝트로 지정해 실행합니다.

## 🚀 향후 개선 사항

- DB 접속 정보와 API 키를 코드에서 분리해 설정 파일·환경 변수로 관리
- 비밀번호 해시 저장
- 여러 파일에 중복된 DB 연결 코드를 하나로 통합
- 일정 알림을 Windows 알림 센터와 연동
- 채팅 서버 재접속·메시지 읽음 표시

## 👤 개발 정보

| 항목 | 내용 |
|------|------|
| **구분** | 1차 팀 프로젝트 |
| **개발 기간** | 2026.08.10 ~ 2026.08.21 |
| **개발 인원** | 5명 |
| **담당 역할** | **일정 사전 알림 및 중복 알림 방지**<br>· 5분·10분·30분·1시간·2시간 전 알림 시점 계산, Timer로 30초마다 알림 대상 확인<br>· 일정 ID와 시작 시각을 조합한 키를 HashSet으로 관리해 같은 일정의 알림 반복 방지<br>· 입력 포커스를 유지하는 오른쪽 아래 알림창, 동시 알림 위로 쌓기와 5초 자동 종료<br>**SMTP 기반 공유 캘린더 초대코드 전송**<br>· Gmail SMTP로 캘린더 이름·참가 코드·참여 방법을 담은 초대 메일 전송<br>· 쉼표로 구분한 여러 수신자 처리, 중복 제거와 `MailAddress` 형식 검사<br>· 수신자별 발송 결과 집계와 오류 안내, 전송 로직 분리로 생성·추가 초대 화면에서 재사용 |
