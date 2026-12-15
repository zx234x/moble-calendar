CREATE DATABASE  IF NOT EXISTS `teamproject` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `teamproject`;
-- MySQL dump 10.13  Distrib 8.0.34, for Win64 (x86_64)
--
-- Host: localhost    Database: teamproject
-- ------------------------------------------------------
-- Server version	8.2.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `shared_calendar`
--

DROP TABLE IF EXISTS `shared_calendar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shared_calendar` (
  `shared_calendar_id` int NOT NULL AUTO_INCREMENT,
  `owner_user_id` int NOT NULL,
  `room_name` varchar(100) NOT NULL,
  `room_code` varchar(20) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `owner_only_edit` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`shared_calendar_id`),
  UNIQUE KEY `uq_shared_calendar_room_code` (`room_code`),
  KEY `fk_shared_calendar_owner` (`owner_user_id`),
  CONSTRAINT `fk_shared_calendar_owner` FOREIGN KEY (`owner_user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `shared_calendar_chat`
--

DROP TABLE IF EXISTS `shared_calendar_chat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shared_calendar_chat` (
  `chat_id` bigint NOT NULL AUTO_INCREMENT,
  `shared_calendar_id` int NOT NULL,
  `sender_user_id` int NOT NULL,
  `message` varchar(1000) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`chat_id`),
  KEY `fk_chat_sender` (`sender_user_id`),
  KEY `idx_chat_room` (`shared_calendar_id`,`chat_id`),
  CONSTRAINT `fk_chat_calendar` FOREIGN KEY (`shared_calendar_id`) REFERENCES `shared_calendar` (`shared_calendar_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_chat_sender` FOREIGN KEY (`sender_user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=80 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `shared_calendar_member`
--

DROP TABLE IF EXISTS `shared_calendar_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shared_calendar_member` (
  `member_id` int NOT NULL AUTO_INCREMENT,
  `shared_calendar_id` int NOT NULL,
  `user_id` int NOT NULL,
  `color_index` int NOT NULL DEFAULT '1',
  `joined_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`member_id`),
  UNIQUE KEY `uq_shared_calendar_member` (`shared_calendar_id`,`user_id`),
  KEY `fk_shared_member_user` (`user_id`),
  CONSTRAINT `fk_shared_member_calendar` FOREIGN KEY (`shared_calendar_id`) REFERENCES `shared_calendar` (`shared_calendar_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shared_member_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=54 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `shared_calendar_schedule`
--

DROP TABLE IF EXISTS `shared_calendar_schedule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shared_calendar_schedule` (
  `schedule_id` int NOT NULL AUTO_INCREMENT,
  `shared_calendar_id` int NOT NULL,
  `writer_user_id` int NOT NULL,
  `is_all_members` tinyint(1) NOT NULL DEFAULT '0',
  `title` varchar(100) NOT NULL,
  `start_date` datetime NOT NULL,
  `end_date` datetime NOT NULL,
  `category_id` varchar(100) DEFAULT NULL,
  `color` int DEFAULT NULL,
  `important` tinyint(1) NOT NULL DEFAULT '0',
  `notification` int NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `repeat_type` varchar(20) NOT NULL DEFAULT 'NONE',
  `repeat_interval` int NOT NULL DEFAULT '1',
  `repeat_end_date` date DEFAULT NULL,
  `repeat_group_id` varchar(36) DEFAULT NULL,
  PRIMARY KEY (`schedule_id`),
  KEY `fk_shared_schedule_calendar` (`shared_calendar_id`),
  KEY `fk_shared_schedule_writer` (`writer_user_id`),
  CONSTRAINT `fk_shared_schedule_calendar` FOREIGN KEY (`shared_calendar_id`) REFERENCES `shared_calendar` (`shared_calendar_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shared_schedule_writer` FOREIGN KEY (`writer_user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `shared_calendar_schedule_member`
--

DROP TABLE IF EXISTS `shared_calendar_schedule_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shared_calendar_schedule_member` (
  `schedule_member_id` int NOT NULL AUTO_INCREMENT,
  `schedule_id` int NOT NULL,
  `user_id` int NOT NULL,
  PRIMARY KEY (`schedule_member_id`),
  UNIQUE KEY `uq_shared_schedule_member` (`schedule_id`,`user_id`),
  KEY `fk_shared_schedule_member_user` (`user_id`),
  CONSTRAINT `fk_shared_schedule_member_schedule` FOREIGN KEY (`schedule_id`) REFERENCES `shared_calendar_schedule` (`schedule_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_shared_schedule_member_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user`
--

DROP TABLE IF EXISTS `user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `login_id` varchar(50) NOT NULL,
  `pw` varchar(255) NOT NULL,
  `name` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `premium` tinyint NOT NULL DEFAULT '0',
  `theme` int NOT NULL DEFAULT '0',
  `font` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `login_id_UNIQUE` (`login_id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user_cal`
--

DROP TABLE IF EXISTS `user_cal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_cal` (
  `cal_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `title` varchar(100) NOT NULL,
  `start_date` datetime NOT NULL,
  `end_date` datetime NOT NULL,
  `category_id` varchar(50) NOT NULL,
  `color` int DEFAULT NULL,
  `important` tinyint NOT NULL DEFAULT '0',
  `notification` int NOT NULL,
  `calendar_id` int NOT NULL,
  `repeat_type` varchar(20) NOT NULL DEFAULT 'NONE',
  `repeat_interval` int NOT NULL DEFAULT '1',
  `repeat_end_date` date DEFAULT NULL,
  `repeat_group_id` varchar(36) DEFAULT NULL,
  PRIMARY KEY (`cal_id`),
  KEY `fk_user_cal_user_idx` (`user_id`),
  KEY `fk_user_cal_calendar_id_idx` (`calendar_id`),
  CONSTRAINT `fk_user_cal_calendar_id` FOREIGN KEY (`calendar_id`) REFERENCES `user_calendar` (`calendar_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_user_cal_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user_calendar`
--

DROP TABLE IF EXISTS `user_calendar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_calendar` (
  `calendar_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `calendar_name` varchar(100) NOT NULL,
  PRIMARY KEY (`calendar_id`),
  KEY `fk_user_calendar_user_id_idx` (`user_id`),
  CONSTRAINT `fk_user_calendar_user_id` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user_dday`
--

DROP TABLE IF EXISTS `user_dday`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_dday` (
  `dday_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `date` date NOT NULL,
  `content` varchar(50) NOT NULL,
  `type` tinyint NOT NULL,
  PRIMARY KEY (`dday_id`),
  KEY `fk_user_dday_user_id_idx` (`user_id`),
  CONSTRAINT `fk_user_dday_user_id` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user_diary`
--

DROP TABLE IF EXISTS `user_diary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_diary` (
  `diary_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `content` varchar(1000) NOT NULL,
  `title` varchar(50) NOT NULL,
  `date` date NOT NULL,
  PRIMARY KEY (`diary_id`),
  KEY `fk_user_diary_user_id_idx` (`user_id`),
  CONSTRAINT `fk_user_diary_user_id` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user_planner`
--

DROP TABLE IF EXISTS `user_planner`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_planner` (
  `planner_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `date` date NOT NULL,
  `title` varchar(200) NOT NULL,
  `completed` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`planner_id`),
  KEY `fk_user_planner_user_id_idx` (`user_id`),
  CONSTRAINT `fk_user_planner_user_id` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=306 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user_planner_time`
--

DROP TABLE IF EXISTS `user_planner_time`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_planner_time` (
  `time_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `date` date NOT NULL,
  `title` varchar(200) DEFAULT NULL,
  `hour` int NOT NULL,
  `start_m` int NOT NULL,
  `end_m` int NOT NULL,
  `color_r` int NOT NULL,
  `color_g` int NOT NULL,
  `color_b` int NOT NULL,
  PRIMARY KEY (`time_id`),
  KEY `fk_user_planner_time_user_id_idx` (`user_id`),
  CONSTRAINT `fk_user_planner_time_user_id` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=361 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user_tab`
--

DROP TABLE IF EXISTS `user_tab`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_tab` (
  `tab_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `title` varchar(100) NOT NULL,
  `tab_type` int NOT NULL,
  `calendar_id` int DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `shared_calendar_id` int DEFAULT NULL,
  PRIMARY KEY (`tab_id`),
  KEY `fk_user_tab_user_id` (`user_id`),
  KEY `fk_user_tab_calendar_id` (`calendar_id`),
  KEY `fk_user_tab_shared_calendar` (`shared_calendar_id`),
  CONSTRAINT `fk_user_tab_calendar_id` FOREIGN KEY (`calendar_id`) REFERENCES `user_calendar` (`calendar_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_user_tab_shared_calendar` FOREIGN KEY (`shared_calendar_id`) REFERENCES `shared_calendar` (`shared_calendar_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_user_tab_user_id` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1287 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `user_timetable`
--

DROP TABLE IF EXISTS `user_timetable`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_timetable` (
  `timetable_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `subject` varchar(100) NOT NULL,
  `classroom` varchar(100) DEFAULT NULL,
  `dayofweek` int NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `category_id` varchar(50) NOT NULL,
  `color` int DEFAULT NULL,
  PRIMARY KEY (`timetable_id`),
  KEY `fk_user_timetable_user_id_idx` (`user_id`),
  CONSTRAINT `fk_user_timetable_user_id` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-08-21 17:30:56
