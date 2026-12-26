/*M!999999\- enable the sandbox mode */ 

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;
DROP TABLE IF EXISTS `active_users_with_location`;
/*!50001 DROP VIEW IF EXISTS `active_users_with_location`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `active_users_with_location` AS SELECT
 NULL AS `id`,
 NULL AS `email`,
 NULL AS `display_name`,
 NULL AS `current_latitude`,
 NULL AS `current_longitude`,
 NULL AS `is_online`,
 NULL AS `last_seen`,
 NULL AS `allow_community_alerts`,
 NULL AS `alert_radius`,
 NULL AS `notify_push`,
 NULL AS `notify_sound`,
 NULL AS `notify_email` */;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `alert_responses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `alert_responses` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `alert_id` int(11) NOT NULL,
  `responder_id` int(11) NOT NULL,
  `response_time` timestamp NOT NULL DEFAULT current_timestamp(),
  `current_latitude` decimal(10,8) DEFAULT NULL,
  `current_longitude` decimal(11,8) DEFAULT NULL,
  `eta_minutes` int(11) DEFAULT NULL,
  `status` enum('responding','arrived','cancelled') DEFAULT 'responding',
  `message` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_alert_id` (`alert_id`),
  KEY `idx_responder_id` (`responder_id`),
  KEY `idx_status` (`status`),
  KEY `idx_response_time` (`response_time`),
  KEY `idx_alert_responses_alert_status` (`alert_id`,`status`),
  CONSTRAINT `alert_responses_ibfk_1` FOREIGN KEY (`alert_id`) REFERENCES `panic_alerts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `alert_responses_ibfk_2` FOREIGN KEY (`responder_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `alert_responses` WRITE;
/*!40000 ALTER TABLE `alert_responses` DISABLE KEYS */;
/*!40000 ALTER TABLE `alert_responses` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `update_responders_count_insert` AFTER INSERT ON `alert_responses` FOR EACH ROW BEGIN
    UPDATE panic_alerts
    SET responders_count = (
        SELECT COUNT(*)
        FROM alert_responses
        WHERE alert_id = NEW.alert_id
          AND status = 'responding'
    )
    WHERE id = NEW.alert_id;
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `update_responders_count_update` AFTER UPDATE ON `alert_responses` FOR EACH ROW BEGIN
    UPDATE panic_alerts
    SET responders_count = (
        SELECT COUNT(*)
        FROM alert_responses
        WHERE alert_id = NEW.alert_id
          AND status = 'responding'
    )
    WHERE id = NEW.alert_id;
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `alerts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `alerts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `type` enum('emergency','warning','info','update') DEFAULT 'info',
  `severity` enum('low','medium','high','critical') DEFAULT 'medium',
  `location_name` varchar(255) DEFAULT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `radius_km` decimal(5,2) DEFAULT 1.00,
  `start_time` datetime DEFAULT current_timestamp(),
  `end_time` datetime DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `source_type` enum('system','user_report','admin','police','community') DEFAULT 'system',
  `source_user_id` int(11) DEFAULT NULL,
  `related_report_id` int(11) DEFAULT NULL,
  `views_count` int(11) DEFAULT 0,
  `acknowledgments_count` int(11) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `source_user_id` (`source_user_id`),
  KEY `related_report_id` (`related_report_id`),
  KEY `type` (`type`),
  KEY `severity` (`severity`),
  KEY `is_active` (`is_active`),
  KEY `start_time` (`start_time`),
  KEY `latitude` (`latitude`,`longitude`),
  KEY `source_type` (`source_type`),
  KEY `location_name` (`location_name`(100)),
  KEY `idx_alerts_active_time` (`is_active`,`start_time`),
  KEY `idx_alerts_severity` (`severity`,`type`),
  KEY `idx_alerts_geo` (`latitude`,`longitude`),
  FULLTEXT KEY `ft_alert_search` (`title`,`description`,`location_name`),
  CONSTRAINT `alerts_ibfk_1` FOREIGN KEY (`source_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `alerts_ibfk_2` FOREIGN KEY (`related_report_id`) REFERENCES `incident_reports` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=210 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `alerts` WRITE;
/*!40000 ALTER TABLE `alerts` DISABLE KEYS */;
/*!40000 ALTER TABLE `alerts` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `area_safety_scores`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `area_safety_scores` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `area_name` varchar(255) NOT NULL,
  `ward_number` varchar(20) DEFAULT NULL,
  `union_name` varchar(100) DEFAULT NULL,
  `division_id` int(11) NOT NULL,
  `district_id` int(11) NOT NULL,
  `upazila_id` int(11) DEFAULT NULL,
  `safety_score` decimal(5,2) DEFAULT 0.00,
  `incident_rate_score` decimal(5,2) DEFAULT 0.00,
  `resolution_rate_score` decimal(5,2) DEFAULT 0.00,
  `response_time_score` decimal(5,2) DEFAULT 0.00,
  `user_ratings_score` decimal(5,2) DEFAULT 0.00,
  `critical_incidents_score` decimal(5,2) DEFAULT 0.00,
  `total_incidents` int(11) DEFAULT 0,
  `resolved_incidents` int(11) DEFAULT 0,
  `critical_incidents` int(11) DEFAULT 0,
  `response_time_avg_hours` decimal(8,2) DEFAULT 0.00,
  `last_updated` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `area_unique` (`district_id`,`upazila_id`,`union_name`,`ward_number`),
  KEY `idx_area_division` (`division_id`),
  KEY `idx_area_safety_score` (`safety_score`),
  KEY `area_safety_scores_ibfk_3` (`upazila_id`),
  KEY `idx_area_score` (`safety_score`),
  KEY `idx_area_district` (`district_id`,`division_id`),
  CONSTRAINT `area_safety_scores_ibfk_1` FOREIGN KEY (`division_id`) REFERENCES `divisions` (`id`),
  CONSTRAINT `area_safety_scores_ibfk_2` FOREIGN KEY (`district_id`) REFERENCES `districts` (`id`),
  CONSTRAINT `area_safety_scores_ibfk_3` FOREIGN KEY (`upazila_id`) REFERENCES `upazilas` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `area_safety_scores` WRITE;
/*!40000 ALTER TABLE `area_safety_scores` DISABLE KEYS */;
INSERT INTO `area_safety_scores` VALUES
(1,'Dhanmondi','52',NULL,1,1,1,7.50,7.00,8.00,7.50,7.50,8.00,12,9,1,1.20,'2026-02-15 21:11:47','2026-02-15 21:11:47'),
(2,'Mirpur','1',NULL,1,1,2,6.80,6.50,7.00,6.80,7.00,6.50,18,12,3,1.50,'2026-02-15 21:11:47','2026-02-15 21:11:47'),
(3,'Uttara','1',NULL,1,1,3,7.20,7.00,7.50,7.20,7.20,7.00,8,6,1,1.00,'2026-02-15 21:11:47','2026-02-15 21:11:47'),
(4,'Gulshan','19',NULL,1,1,4,7.80,8.00,8.00,7.50,7.80,8.00,6,5,0,0.80,'2026-02-15 21:11:47','2026-02-15 21:11:47'),
(5,'Mohammadpur','15',NULL,1,1,6,6.50,6.00,6.50,6.50,6.80,6.00,15,9,2,1.80,'2026-02-15 21:11:47','2026-02-15 21:11:47'),
(6,'Badda','11',NULL,1,1,7,6.90,6.50,7.00,7.00,7.00,6.50,10,7,2,1.40,'2026-02-15 21:11:47','2026-02-15 21:11:47');
/*!40000 ALTER TABLE `area_safety_scores` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `audit_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `table_name` varchar(50) DEFAULT NULL,
  `record_id` int(11) DEFAULT NULL,
  `old_values` text DEFAULT NULL,
  `new_values` text DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `request_url` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `action` (`action`),
  KEY `table_name` (`table_name`),
  KEY `created_at` (`created_at`),
  KEY `idx_audit_user_time` (`user_id`,`created_at`),
  KEY `idx_audit_action` (`action`),
  KEY `idx_audit_table` (`table_name`,`record_id`),
  CONSTRAINT `audit_logs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=277 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `audit_logs` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `certificates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `certificates` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `enrollment_id` int(11) DEFAULT NULL,
  `certificate_number` varchar(100) NOT NULL,
  `certificate_file_path` varchar(500) DEFAULT NULL,
  `verification_code` varchar(50) DEFAULT NULL,
  `issued_at` datetime DEFAULT current_timestamp(),
  `expires_at` date DEFAULT NULL,
  `is_verified` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `certificate_number` (`certificate_number`),
  UNIQUE KEY `verification_code` (`verification_code`),
  KEY `user_id` (`user_id`),
  KEY `course_id` (`course_id`),
  KEY `enrollment_id` (`enrollment_id`),
  CONSTRAINT `certificates_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `certificates_ibfk_2` FOREIGN KEY (`course_id`) REFERENCES `safety_courses` (`id`) ON DELETE CASCADE,
  CONSTRAINT `certificates_ibfk_3` FOREIGN KEY (`enrollment_id`) REFERENCES `course_enrollments` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `certificates` WRITE;
/*!40000 ALTER TABLE `certificates` DISABLE KEYS */;
/*!40000 ALTER TABLE `certificates` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `course_enrollments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `course_enrollments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `progress_percentage` decimal(5,2) DEFAULT 0.00,
  `status` enum('enrolled','in_progress','completed','dropped') DEFAULT 'enrolled',
  `started_at` datetime DEFAULT current_timestamp(),
  `completed_at` datetime DEFAULT NULL,
  `certificate_issued` tinyint(1) DEFAULT 0,
  `certificate_id` varchar(100) DEFAULT NULL,
  `rating` int(1) DEFAULT NULL,
  `feedback` text DEFAULT NULL,
  `last_accessed_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_course` (`user_id`,`course_id`),
  UNIQUE KEY `idx_enroll_unique` (`user_id`,`course_id`),
  KEY `course_id` (`course_id`),
  KEY `user_id` (`user_id`),
  KEY `status` (`status`),
  KEY `idx_enroll_status` (`status`),
  CONSTRAINT `course_enrollments_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `course_enrollments_ibfk_2` FOREIGN KEY (`course_id`) REFERENCES `safety_courses` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `course_enrollments` WRITE;
/*!40000 ALTER TABLE `course_enrollments` DISABLE KEYS */;
/*!40000 ALTER TABLE `course_enrollments` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `disputes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `disputes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `report_id` int(11) NOT NULL,
  `reason` enum('false_accusation','wrong_person','misunderstanding','malicious_report','other') NOT NULL,
  `description` text NOT NULL,
  `status` enum('pending','under_review','approved','rejected','closed') DEFAULT 'pending',
  `evidence_files` text DEFAULT NULL,
  `supporting_documents` text DEFAULT NULL,
  `reviewed_by` int(11) DEFAULT NULL,
  `reviewed_at` datetime DEFAULT NULL,
  `review_notes` text DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `reviewed_by` (`reviewed_by`),
  KEY `user_id` (`user_id`),
  KEY `report_id` (`report_id`),
  KEY `status` (`status`),
  KEY `reason` (`reason`),
  KEY `created_at` (`created_at`),
  KEY `idx_disputes_status` (`status`,`created_at`),
  KEY `idx_disputes_report` (`report_id`),
  CONSTRAINT `disputes_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `disputes_ibfk_2` FOREIGN KEY (`report_id`) REFERENCES `incident_reports` (`id`) ON DELETE CASCADE,
  CONSTRAINT `disputes_ibfk_3` FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `disputes` WRITE;
/*!40000 ALTER TABLE `disputes` DISABLE KEYS */;
/*!40000 ALTER TABLE `disputes` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `districts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `districts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `division_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `bbs_code` varchar(10) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `districts_name_unique` (`division_id`,`name`),
  KEY `districts_division_idx` (`division_id`),
  CONSTRAINT `districts_ibfk_1` FOREIGN KEY (`division_id`) REFERENCES `divisions` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `districts` WRITE;
/*!40000 ALTER TABLE `districts` DISABLE KEYS */;
INSERT INTO `districts` VALUES
(1,1,'Dhaka','3026','2026-02-15 20:01:29','2026-02-15 20:01:29');
/*!40000 ALTER TABLE `districts` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `divisions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `divisions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `code` varchar(10) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `divisions_name_unique` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `divisions` WRITE;
/*!40000 ALTER TABLE `divisions` DISABLE KEYS */;
INSERT INTO `divisions` VALUES
(1,'Dhaka','DHK','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(2,'Chittagong','CTG','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(3,'Rajshahi','RAJ','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(4,'Khulna','KHU','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(5,'Sylhet','SYL','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(6,'Barisal','BAR','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(7,'Rangpur','RAN','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(8,'Mymensingh','MYM','2026-02-15 20:01:29','2026-02-15 20:01:29');
/*!40000 ALTER TABLE `divisions` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `emergency_contacts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `emergency_contacts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `contact_name` varchar(100) NOT NULL,
  `phone_number` varchar(20) NOT NULL,
  `relationship` varchar(50) DEFAULT NULL,
  `priority` int(1) DEFAULT 1,
  `is_verified` tinyint(1) DEFAULT 0,
  `notification_methods` text DEFAULT 'sms,call',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `is_active` (`is_active`),
  CONSTRAINT `emergency_contacts_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `emergency_contacts` WRITE;
/*!40000 ALTER TABLE `emergency_contacts` DISABLE KEYS */;
/*!40000 ALTER TABLE `emergency_contacts` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `emergency_services`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `emergency_services` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `name_bn` varchar(255) DEFAULT NULL COMMENT 'Bangla name',
  `type` enum('police_station','hospital','fire_station','womens_helpdesk','ngo') NOT NULL,
  `address` text DEFAULT NULL,
  `address_bn` text DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `emergency_phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  `latitude` decimal(10,8) NOT NULL,
  `longitude` decimal(11,8) NOT NULL,
  `location` point NOT NULL,
  `operating_hours` varchar(100) DEFAULT '24/7',
  `has_womens_cell` tinyint(1) DEFAULT 0 COMMENT 'Has dedicated women support',
  `has_emergency_unit` tinyint(1) DEFAULT 1,
  `verified` tinyint(1) DEFAULT 0,
  `rating` decimal(2,1) DEFAULT 0.0,
  `total_ratings` int(11) DEFAULT 0,
  `image_url` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `type` (`type`),
  KEY `has_womens_cell` (`has_womens_cell`),
  SPATIAL KEY `location` (`location`)
) ENGINE=InnoDB AUTO_INCREMENT=112 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `emergency_services` WRITE;
/*!40000 ALTER TABLE `emergency_services` DISABLE KEYS */;
INSERT INTO `emergency_services` VALUES
(12,'Mohammadpur Thana','মোহাম্মদপুর থানা','police_station','Mohammadpur, Dhaka',NULL,'01320040200','999',NULL,NULL,23.76200000,90.36500000,0xE610000001010000008FC2F5285C975640508D976E12C33740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(13,'Badda Thana','বাড্ডা থানা','police_station','Badda, Dhaka',NULL,'01320040500','999',NULL,NULL,23.78500000,90.44200000,0xE610000001010000003F355EBA499C5640295C8FC2F5C83740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(14,'Paltan Thana','পল্টন থানা','police_station','Paltan, Dhaka',NULL,'01320040100','999',NULL,NULL,23.73000000,90.41200000,0xE61000000101000000EE7C3F355E9A56407B14AE47E1BA3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(15,'Motijheel Thana','মতিঝিল থানা','police_station','Motijheel C/A, Dhaka',NULL,'01320040350','999',NULL,NULL,23.72500000,90.41800000,0xE61000000101000000986E1283C09A56409A99999999B93740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(16,'Khilgaon Thana','খিলগাঁও থানা','police_station','Khilgaon, Dhaka',NULL,'01320040600','999',NULL,NULL,23.75220000,90.43350000,0xE6100000010100000039B4C876BE9B56401B0DE02D90C03740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(17,'Jatrabari Thana','যাত্রাবাড়ী থানা','police_station','Jatrabari, Dhaka',NULL,'01320040700','999',NULL,NULL,23.71850000,90.43480000,0xE61000000101000000401361C3D39B56400E2DB29DEFB73740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(18,'Demra Thana','ডেমরা থানা','police_station','Demra, Dhaka',NULL,'01320040900','999',NULL,NULL,23.71020000,90.44450000,0xE610000001010000009CC420B0729C5640849ECDAACFB53740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(19,'Rampura Thana','রামপুরা থানা','police_station','Rampura, Dhaka',NULL,'01320041000','999',NULL,NULL,23.76250000,90.42480000,0xE61000000101000000D0D556EC2F9B56403333333333C33740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(20,'Pallabi Thana','পল্লবী থানা','police_station','Pallabi, Mirpur, Dhaka',NULL,'01320041100','999',NULL,NULL,23.81250000,90.35820000,0xE61000000101000000575BB1BFEC9656400000000000D03740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(21,'Adabor Thana','আদাবর থানা','police_station','Adabor, Dhaka',NULL,'01320041300','999',NULL,NULL,23.74720000,90.36480000,0xE610000001010000002C6519E2589756403A92CB7F48BF3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(22,'Sher-e-Bangla Nagar Thana','শেরেবাংলা নগর থানা','police_station','Sher-e-Bangla Nagar, Dhaka',NULL,'01320041400','999',NULL,NULL,23.78200000,90.38000000,0xE61000000101000000B81E85EB51985640D578E92631C83740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(23,'Shahbagh Thana','শাহবাগ থানা','police_station','Shahbagh, Dhaka',NULL,'01320041500','999',NULL,NULL,23.73700000,90.39500000,0xE61000000101000000E17A14AE47995640E9263108ACBC3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(24,'Kotwali Thana','কোতোয়ালি থানা','police_station','Kotwali, Old Dhaka',NULL,'01320040150','999',NULL,NULL,23.72200000,90.40800000,0xE61000000101000000273108AC1C9A564046B6F3FDD4B83740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(25,'Cantonment Thana','ক্যান্টনমেন্ট থানা','police_station','Dhaka Cantonment',NULL,'01320041700','999',NULL,NULL,23.83500000,90.40000000,0xE610000001010000009A99999999995640F6285C8FC2D53740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(26,'Turag Thana','তুরাগ থানা','police_station','Turag, Dhaka',NULL,'01320041800','999',NULL,NULL,23.87800000,90.38500000,0xE61000000101000000713D0AD7A398564054E3A59BC4E03740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(27,'Banani Thana','বনানী থানা','police_station','Banani, Dhaka',NULL,'01320041200','999',NULL,NULL,23.79370000,90.40330000,0xE61000000101000000849ECDAACF995640D0D556EC2FCB3740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(28,'Gulshan Thana','গুলশান থানা','police_station','Gulshan 1, Dhaka',NULL,'01320041150','999',NULL,NULL,23.77970000,90.41540000,0xE610000001010000008AB0E1E9959A5640F2B0506B9AC73740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(29,'Uttara West Thana','উত্তরা পশ্চিম থানা','police_station','Sector 3, Uttara, Dhaka',NULL,'01320041550','999',NULL,NULL,23.86310000,90.39210000,0xE61000000101000000BE30992A18995640772D211FF4DC3740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(30,'Dhanmondi Thana','ধানমন্ডি থানা','police_station','Road 6, Dhanmondi, Dhaka',NULL,'01320040300','999',NULL,NULL,23.74080000,90.38110000,0xE610000001010000005C2041F16398564076E09C11A5BD3740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(31,'Tejgaon Thana','তেজগাঁও থানা','police_station','Tejgaon, Dhaka',NULL,'01320040400','999',NULL,NULL,23.75940000,90.39080000,0xE61000000101000000B7D100DE029956401895D40968C23740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(32,'Dhaka Medical College Hospital','ঢাকা মেডিকেল কলেজ হাসপাতাল','hospital','Bakshibazar, Dhaka',NULL,'02-55165088','10655',NULL,NULL,23.72510000,90.39760000,0xE61000000101000000EF3845477299564061545227A0B93740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(33,'Bangabandhu Sheikh Mujib Medical University','বঙ্গবন্ধু শেখ মুজিব মেডিকেল বিশ্ববিদ্যালয়','hospital','Shahbagh, Dhaka',NULL,'02-55165760','999',NULL,NULL,23.73910000,90.39560000,0xE610000001010000000C93A982519956403E7958A835BD3740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(34,'Kurmitola General Hospital','কুর্মিটোলা জেনারেল হাসপাতাল','hospital','Airport Road, Dhaka',NULL,'02-55062347','999',NULL,NULL,23.82410000,90.41260000,0xE610000001010000001895D409689A564034A2B437F8D23740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(35,'Square Hospital','স্কয়ার হাসপাতাল','hospital','Panthapath, Dhaka',NULL,'02-48115951','10616',NULL,NULL,23.75310000,90.38160000,0xE61000000101000000D50968226C9856401B9E5E29CBC03740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(36,'Evercare Hospital','এভারকেয়ার হাসপাতাল','hospital','Bashundhara R/A, Dhaka',NULL,'02-8431661','10678',NULL,NULL,23.81030000,90.43120000,0xE610000001010000004182E2C7989B5640E5F21FD26FCF3740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(37,'United Hospital','ইউনাইটেড হাসপাতাল','hospital','Gulshan 2, Dhaka',NULL,'02-9852466','10666',NULL,NULL,23.80410000,90.41560000,0xE61000000101000000ED0DBE30999A5640AEB6627FD9CD3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(38,'Birdem General Hospital','বারডেম জেনারেল হাসপাতাল','hospital','Shahbagh, Dhaka',NULL,'02-9661551','999',NULL,NULL,23.73810000,90.39590000,0xE61000000101000000211FF46C56995640772D211FF4BC3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(39,'National Heart Foundation','জাতীয় হৃদরোগ ফাউন্ডেশন','hospital','Mirpur-2, Dhaka',NULL,'02-58051355','999',NULL,NULL,23.80420000,90.36210000,0xE610000001010000006C787AA52C97564076711B0DE0CD3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(40,'Suhrawardy Medical College Hospital','শহীদ সোহরাওয়ার্দী মেডিকেল কলেজ হাসপাতাল','hospital','Sher-e-Bangla Nagar, Dhaka',NULL,'02-9130800','999',NULL,NULL,23.77050000,90.37120000,0xE610000001010000009D11A5BDC19756406891ED7C3FC53740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(41,'Ibn Sina Specialized Hospital','ইবনে সিনা স্পেশালাইজড হাসপাতাল','hospital','Dhanmondi, Dhaka',NULL,'02-9121206','10615',NULL,NULL,23.74560000,90.37230000,0xE61000000101000000401361C3D3975640C9E53FA4DFBE3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(42,'Labaid Specialized Hospital','ল্যাবএইড স্পেশালাইজড হাসপাতাল','hospital','Dhanmondi, Dhaka',NULL,'02-58610793','10606',NULL,NULL,23.74120000,90.38240000,0xE61000000101000000637FD93D7998564092CB7F48BFBD3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(43,'Holy Family Red Crescent Hospital','হলি ফ্যামিলি রেড ক্রিসেন্ট হাসপাতাল','hospital','Eskaton, Dhaka',NULL,'02-48311721','999',NULL,NULL,23.74520000,90.40210000,0xE610000001010000002F6EA301BC995640ADFA5C6DC5BE3740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(44,'Sir Salimullah Medical College','স্যার সলিমুল্লাহ মেডিকেল কলেজ','hospital','Mitford, Dhaka',NULL,'02-57316104','999',NULL,NULL,23.71010000,90.39950000,0xE6100000010100000021B0726891995640BDE3141DC9B53740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(45,'National Institute of Cancer Research','জাতীয় ক্যান্সার গবেষণা ইনস্টিটিউট','hospital','Mohakhali, Dhaka',NULL,'02-9880078','999',NULL,NULL,23.77560000,90.40120000,0xE61000000101000000EFC9C342AD99564011C7BAB88DC63740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(46,'Enam Medical College','এনাম মেডিকেল কলেজ','hospital','Savar (Dhaka Office)',NULL,'01716358146','999',NULL,NULL,23.84560000,90.25820000,0xE61000000101000000F1F44A5986905640637FD93D79D83740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(47,'Delta Hospital','ডেল্টা হাসপাতাল','hospital','Mirpur-1, Dhaka',NULL,'02-58050442','999',NULL,NULL,23.79120000,90.35230000,0xE610000001010000005F984C158C9656405F984C158CCA3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(48,'Popular Specialized Hospital','পপুলার স্পেশালাইজড হাসপাতাল','hospital','Dhanmondi, Dhaka',NULL,'02-9669480','10636',NULL,NULL,23.74010000,90.38310000,0xE610000001010000003FC6DCB58498564005C58F3177BD3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(49,'Central Hospital','সেন্ট্রাল হাসপাতাল','hospital','Green Road, Dhaka',NULL,'02-9660015','999',NULL,NULL,23.74410000,90.38620000,0xE61000000101000000C66D3480B79856401FF46C567DBE3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(50,'Kidney Foundation Hospital','কিডনি ফাউন্ডেশন হাসপাতাল','hospital','Mirpur-2, Dhaka',NULL,'02-58054708','999',NULL,NULL,23.80550000,90.36010000,0xE6100000010100000089D2DEE00B97564091ED7C3F35CE3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(51,'Infectious Diseases Hospital','সংক্রামক ব্যাধি হাসপাতাল','hospital','Mohakhali, Dhaka',NULL,'02-9898155','999',NULL,NULL,23.77820000,90.40250000,0xE61000000101000000F6285C8FC299564048BF7D1D38C73740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:04','2026-02-15 16:10:04'),
(52,'Fire Service HQ','ফায়ার সার্ভিস সদর দপ্তর','fire_station','Kazi Alauddin Road, Dhaka',NULL,'02-223355555','16163',NULL,NULL,23.72250000,90.40720000,0xE6100000010100000099BB96900F9A5640295C8FC2F5B83740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(53,'Mohammadpur Fire Station','মোহাম্মদপুর ফায়ার স্টেশন','fire_station','Mohammadpur, Dhaka',NULL,'02-9112222','999',NULL,NULL,23.75880000,90.35880000,0xE6100000010100000082734694F69656406E3480B740C23740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(54,'Siddique Bazar Fire Station','সিদ্দিক বাজার ফায়ার স্টেশন','fire_station','Gulistan, Dhaka',NULL,'02-9555555','999',NULL,NULL,23.72350000,90.40950000,0xE6100000010100000091ED7C3F359A5640F0A7C64B37B93740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(55,'Mirpur Fire Station','মিরপুর ফায়ার স্টেশন','fire_station','Mirpur-10, Dhaka',NULL,'02-9010214','999',NULL,NULL,23.80680000,90.36880000,0xE61000000101000000F2B0506B9A975640AD69DE718ACE3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(56,'Kurmitola Fire Station','কুর্মিটোলা ফায়ার স্টেশন','fire_station','Airport Road, Dhaka',NULL,'02-8931111','999',NULL,NULL,23.82650000,90.41320000,0xE6100000010100000043AD69DE719A5640DD24068195D33740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(57,'Tejgaon Fire Station','তেজগাঁও ফায়ার স্টেশন','fire_station','Tejgaon Industrial Area, Dhaka',NULL,'02-9113333','999',NULL,NULL,23.76540000,90.39540000,0xE61000000101000000A835CD3B4E995640C05B2041F1C33740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(58,'Khilgaon Fire Station','খিলগাঁও ফায়ার স্টেশন','fire_station','Khilgaon, Dhaka',NULL,'02-7212121','999',NULL,NULL,23.75350000,90.43120000,0xE610000001010000004182E2C7989B564037894160E5C03740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(59,'Postagola Fire Station','পোস্তগোলা ফায়ার স্টেশন','fire_station','Postagola, Dhaka',NULL,'02-7440022','999',NULL,NULL,23.69230000,90.43540000,0xE610000001010000006B2BF697DD9B56405305A3923AB13740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(60,'Lalbagh Fire Station','লালবাগ ফায়ার স্টেশন','fire_station','Lalbagh, Old Dhaka',NULL,'02-7313333','999',NULL,NULL,23.71880000,90.38880000,0xE61000000101000000D42B6519E2985640645DDC4603B83740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(61,'Hazaribagh Fire Station','হাজারীবাগ ফায়ার স্টেশন','fire_station','Hazaribagh, Dhaka',NULL,'02-9661122','999',NULL,NULL,23.73450000,90.36540000,0xE61000000101000000567DAEB66297564079E9263108BC3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(62,'Uttara Fire Station','উত্তরা ফায়ার স্টেশন','fire_station','Sector-3, Uttara, Dhaka',NULL,'02-8911111','999',NULL,NULL,23.86450000,90.39540000,0xE61000000101000000A835CD3B4E9956405A643BDF4FDD3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(63,'Savar Fire Station','সাভার ফায়ার স্টেশন','fire_station','Savar, Dhaka',NULL,'02-7741555','999',NULL,NULL,23.84120000,90.26540000,0xE61000000101000000F0164850FC9056402C6519E258D73740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(64,'Palashbari Fire Station','পলাশবাড়ী ফায়ার স্টেশন','fire_station','Ashulia, Dhaka',NULL,'01730336644','999',NULL,NULL,23.91230000,90.28540000,0xE61000000101000000D1915CFE439256400B24287E8CE93740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(65,'Demra Fire Station','ডেমরা ফায়ার স্টেশন','fire_station','Demra, Dhaka',NULL,'02-7500111','999',NULL,NULL,23.71230000,90.44540000,0xE61000000101000000DC68006F819C5640D8F0F44A59B63740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(66,'Keraniganj Fire Station','কেরানীগঞ্জ ফায়ার স্টেশন','fire_station','Keraniganj, Dhaka',NULL,'02-7762222','999',NULL,NULL,23.68230000,90.38540000,0xE6100000010100000038F8C264AA985640910F7A36ABAE3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(67,'Baridhara Fire Station','বারিধারা ফায়ার স্টেশন','fire_station','Baridhara, Dhaka',NULL,'02-9883333','999',NULL,NULL,23.80120000,90.42540000,0xE61000000101000000FAEDEBC0399B5640228E75711BCD3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(68,'Gulshan Fire Station','গুলশান ফায়ার স্টেশন','fire_station','Gulshan-2, Dhaka',NULL,'02-8822222','999',NULL,NULL,23.79230000,90.41540000,0xE610000001010000008AB0E1E9959A5640ED9E3C2CD4CA3740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(69,'Purbachal Fire Station','পূর্বাচল ফায়ার স্টেশন','fire_station','Purbachal, Dhaka',NULL,'01730336699','999',NULL,NULL,23.83230000,90.51540000,0xE61000000101000000F0164850FCA05640F775E09C11D53740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(70,'Basundhara Fire Station','বসুন্ধরা ফায়ার স্টেশন','fire_station','Bashundhara R/A, Dhaka',NULL,'02-8401111','999',NULL,NULL,23.81540000,90.43540000,0xE610000001010000006B2BF697DD9B56408D28ED0DBED03740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(71,'Tongi Fire Station','টঙ্গী ফায়ার স্টেশন','fire_station','Tongi, Dhaka Border',NULL,'02-9811111','999',NULL,NULL,23.89540000,90.40540000,0xE610000001010000001973D712F2995640A1D634EF38E53740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(72,'Victim Support Centre','ভিকটিম সাপোর্ট সেন্টার','womens_helpdesk','Tejgaon Thana Complex, Dhaka',NULL,'01713398328','109',NULL,NULL,23.76020000,90.39120000,0xE610000001010000007E8CB96B09995640516B9A779CC23740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(73,'National Helpline for Violence Against Women','জাতীয় নারী নির্যাতন প্রতিরোধ হেল্পলাইন','womens_helpdesk','Secretariat, Dhaka',NULL,'109','109',NULL,NULL,23.73120000,90.40120000,0xE61000000101000000EFC9C342AD995640D0D556EC2FBB3740,'24/7',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(74,'DMP Womens Help Desk','ডিএমপি নারী সহায়তা ডেস্ক','womens_helpdesk','DMP HQ, Minto Road',NULL,'01713373155','999',NULL,NULL,23.74310000,90.40010000,0xE610000001010000004BC8073D9B99564058A835CD3BBE3740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(75,'One Stop Crisis Centre (DMC)','ওয়ান স্টপ ক্রাইসিস সেন্টার (ডিএমসি)','womens_helpdesk','DMCH, Dhaka',NULL,'01711446544','109',NULL,NULL,23.72510000,90.39760000,0xE61000000101000000EF3845477299564061545227A0B93740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(76,'Bangladesh Mahila Parishad','বাংলাদেশ মহিলা পরিষদ','womens_helpdesk','Sufia Kamal Bhaban, Segunbagicha',NULL,'02-9582156','999',NULL,NULL,23.73450000,90.40670000,0xE6100000010100000020D26F5F079A564079E9263108BC3740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(77,'Naripokkho','নারীপক্ষ','womens_helpdesk','Dhanmondi, Dhaka',NULL,'02-9111457','999',NULL,NULL,23.74560000,90.37560000,0xE610000001010000002B1895D409985640C9E53FA4DFBE3740,'10:00-18:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(78,'BNWLA Help Desk','বিএনডব্লিউএলএ হেল্প ডেস্ক','womens_helpdesk','Adabor, Dhaka',NULL,'02-9110031','999',NULL,NULL,23.77120000,90.36210000,0xE610000001010000006C787AA52C975640DAACFA5C6DC53740,'09:00-17:00',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(79,'Ain o Salish Kendra (ASK)','আইন ও সালিশ কেন্দ্র','womens_helpdesk','Lalmatia, Dhaka',NULL,'01711565638','999',NULL,NULL,23.75540000,90.36870000,0xE610000001010000004182E2C798975640FE65F7E461C13740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(80,'BUP Womens Cell','বিইউপি নারী সেল','womens_helpdesk','Mirpur Cantonment',NULL,'01769021500','999',NULL,NULL,23.83780000,90.35410000,0xE61000000101000000DFE00B93A9965640BC96900F7AD63740,'08:00-16:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(81,'BRAC Legal Aid Center','ব্র্যাক আইন সহায়তা কেন্দ্র','womens_helpdesk','Mohakhali, Dhaka',NULL,'01713063544','999',NULL,NULL,23.77820000,90.40120000,0xE61000000101000000EFC9C342AD99564048BF7D1D38C73740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(82,'Police Womens Network','পুলিশ উইমেন নেটওয়ার্ক','womens_helpdesk','Police HQ, Dhaka',NULL,'01713398300','999',NULL,NULL,23.72560000,90.41230000,0xE6100000010100000003098A1F639A564044FAEDEBC0B93740,'24/7',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(83,'Mohammadpur Womens Desk','মোহাম্মদপুর নারী ডেস্ক','womens_helpdesk','Mohammadpur Thana',NULL,'01320040200','999',NULL,NULL,23.76210000,90.36510000,0xE6100000010100000041F163CC5D975640174850FC18C33740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(84,'Gulshan Womens Desk','গুলশান নারী ডেস্ক','womens_helpdesk','Gulshan Thana',NULL,'01320041150','999',NULL,NULL,23.77980000,90.41550000,0xE610000001010000003BDF4F8D979A5640BA6B09F9A0C73740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(85,'Uttara Womens Desk','উত্তরা নারী ডেস্ক','womens_helpdesk','Uttara Thana',NULL,'01320041550','999',NULL,NULL,23.86320000,90.39220000,0xE61000000101000000705F07CE199956403EE8D9ACFADC3740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(86,'Mirpur Womens Desk','মিরপুর নারী ডেস্ক','womens_helpdesk','Mirpur Thana',NULL,'01320041600','999',NULL,NULL,23.80690000,90.36890000,0xE61000000101000000A4DFBE0E9C975640742497FF90CE3740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(87,'Dhanmondi Womens Desk','ধানমন্ডি নারী ডেস্ক','womens_helpdesk','Dhanmondi Thana',NULL,'01320040300','999',NULL,NULL,23.74090000,90.38120000,0xE610000001010000000E4FAF94659856403D9B559FABBD3740,'24/7',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(88,'Shakti Foundation Helpdesk','শক্তি ফাউন্ডেশন হেল্পডেস্ক','womens_helpdesk','Mirpur-2, Dhaka',NULL,'02-9023456','999',NULL,NULL,23.80540000,90.36230000,0xE61000000101000000D0D556EC2F975640CA32C4B12ECE3740,'09:00-18:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(89,'ActionAid Womens Center','অ্যাকশনএইড নারী কেন্দ্র','womens_helpdesk','Gulshan, Dhaka',NULL,'02-8837111','999',NULL,NULL,23.79120000,90.41230000,0xE6100000010100000003098A1F639A56405F984C158CCA3740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(90,'Blast Legal Aid','ব্লাস্ট আইন সহায়তা','womens_helpdesk','Old Railway District Office',NULL,'02-9662344','999',NULL,NULL,23.72340000,90.41560000,0xE61000000101000000ED0DBE30999A564029ED0DBE30B93740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(91,'Care Bangladesh Helpline','কেয়ার বাংলাদেশ হেল্পলাইন','womens_helpdesk','RAOWA Complex, Mohakhali',NULL,'02-9112344','999',NULL,NULL,23.77450000,90.39560000,0xE610000001010000000C93A9825199564083C0CAA145C63740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(92,'BRAC HQ','ব্র্যাক প্রধান কার্যালয়','ngo','75 Mohakhali, Dhaka',NULL,'02-222281245','999',NULL,NULL,23.77760000,90.40340000,0xE6100000010100000036CD3B4ED19956409E5E29CB10C73740,'09:00-17:00',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(93,'ASA NGO','আশা এনজিও','ngo','Shyamoli, Dhaka',NULL,'02-9116344','999',NULL,NULL,23.77120000,90.36450000,0xE6100000010100000017D9CEF753975640DAACFA5C6DC53740,'09:00-17:00',0,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(94,'Proshika','প্রশিকা','ngo','Mirpur-2, Dhaka',NULL,'02-8016021','999',NULL,NULL,23.80560000,90.36210000,0xE610000001010000006C787AA52C97564058A835CD3BCE3740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(95,'BDRCS HQ','বাংলাদেশ রেড ক্রিসেন্ট সোসাইটি','ngo','Mogbazar, Dhaka',NULL,'02-9330188','999',NULL,NULL,23.75120000,90.40340000,0xE6100000010100000036CD3B4ED199564055C1A8A44EC03740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(96,'CARE Bangladesh','কেয়ার বাংলাদেশ','ngo','Mohakhali, Dhaka',NULL,'02-9112344','999',NULL,NULL,23.77450000,90.39560000,0xE610000001010000000C93A9825199564083C0CAA145C63740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(97,'Save the Children','সেভ দ্য চিলড্রেন','ngo','Gulshan-2, Dhaka',NULL,'02-9861690','999',NULL,NULL,23.79450000,90.41230000,0xE6100000010100000003098A1F639A564008AC1C5A64CB3740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(98,'ICDDR,B','আইসিডিডিআর,বি','ngo','Mohakhali, Dhaka',NULL,'02-9827001','999',NULL,NULL,23.77910000,90.40450000,0xE61000000101000000D9CEF753E39956404850FC1873C73740,'24/7',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(99,'Plan International','প্ল্যান ইন্টারন্যাশনাল','ngo','Gulshan-1, Dhaka',NULL,'02-9861440','999',NULL,NULL,23.78120000,90.41560000,0xE61000000101000000ED0DBE30999A56409CA223B9FCC73740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(100,'ActionAid Bangladesh','অ্যাকশনএইড বাংলাদেশ','ngo','Gulshan, Dhaka',NULL,'02-8837111','999',NULL,NULL,23.79120000,90.41230000,0xE6100000010100000003098A1F639A56405F984C158CCA3740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(101,'World Vision','ওয়ার্ল্ড ভিশন','ngo','Gulshan-2, Dhaka',NULL,'02-9821001','999',NULL,NULL,23.80120000,90.41560000,0xE61000000101000000ED0DBE30999A5640228E75711BCD3740,'09:00-17:00',0,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(102,'Oxfam Bangladesh','অক্সফাম বাংলাদেশ','ngo','Banani, Dhaka',NULL,'02-9852444','999',NULL,NULL,23.79340000,90.40450000,0xE61000000101000000D9CEF753E39956407AA52C431CCB3740,'09:00-17:00',1,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(103,'Islamic Relief','ইসলামিক রিলিফ','ngo','Baridhara, Dhaka',NULL,'02-9842344','999',NULL,NULL,23.79450000,90.42340000,0xE61000000101000000174850FC189B564008AC1C5A64CB3740,'09:00-17:00',0,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(104,'Christian Aid','ক্রিশ্চিয়ান এইড','ngo','Gulshan, Dhaka',NULL,'02-9856788','999',NULL,NULL,23.78450000,90.41560000,0xE61000000101000000ED0DBE30999A564046B6F3FDD4C83740,'09:00-17:00',0,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(105,'WaterAid Bangladesh','ওয়াটারএইড বাংলাদেশ','ngo','Gulshan, Dhaka',NULL,'02-8815433','999',NULL,NULL,23.77890000,90.41450000,0xE610000001010000004A0C022B879A5640BADA8AFD65C73740,'09:00-17:00',0,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(106,'Heifer International','হাইফার ইন্টারন্যাশনাল','ngo','Uttara, Dhaka',NULL,'02-8956744','999',NULL,NULL,23.86540000,90.39560000,0xE610000001010000000C93A982519956405AF5B9DA8ADD3740,'09:00-17:00',0,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(107,'Friendship NGO','ফ্রেন্ডশিপ এনজিও','ngo','Baridhara, Dhaka',NULL,'02-9856433','999',NULL,NULL,23.79560000,90.42560000,0xE610000001010000005E4BC8073D9B564096B20C71ACCB3740,'09:00-17:00',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(108,'Sajida Foundation','সাজিদা ফাউন্ডেশন','ngo','Gulshan, Dhaka',NULL,'02-9854322','999',NULL,NULL,23.77560000,90.41560000,0xE61000000101000000ED0DBE30999A564011C7BAB88DC63740,'09:00-17:00',0,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(109,'DAM (Ahsania Mission)','ঢাকা আহ্ছানিয়া মিশন','ngo','Dhanmondi, Dhaka',NULL,'02-9123422','999',NULL,NULL,23.74560000,90.38560000,0xE610000001010000009B559FABAD985640C9E53FA4DFBE3740,'09:00-17:00',1,1,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(110,'Practical Action','প্র্যাকটিক্যাল অ্যাকশন','ngo','Uttara, Dhaka',NULL,'02-8954322','999',NULL,NULL,23.87560000,90.39560000,0xE610000001010000000C93A98251995640AA60545227E03740,'09:00-17:00',0,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05'),
(111,'Muslim Aid','মুসলিম এইড','ngo','Mohammadpur, Dhaka',NULL,'02-9123411','999',NULL,NULL,23.75560000,90.36560000,0xE61000000101000000BADA8AFD659756408CDB68006FC13740,'09:00-17:00',0,0,1,0.0,0,NULL,'2026-02-15 16:10:05','2026-02-15 16:10:05');
/*!40000 ALTER TABLE `emergency_services` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `group_alert_acknowledgments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `group_alert_acknowledgments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `alert_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `acknowledged_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `alert_user` (`alert_id`,`user_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `group_alert_acknowledgments_ibfk_1` FOREIGN KEY (`alert_id`) REFERENCES `group_alerts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `group_alert_acknowledgments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `group_alert_acknowledgments` WRITE;
/*!40000 ALTER TABLE `group_alert_acknowledgments` DISABLE KEYS */;
/*!40000 ALTER TABLE `group_alert_acknowledgments` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `group_alerts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `group_alerts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) NOT NULL,
  `posted_by` int(11) NOT NULL,
  `alert_type` enum('safety_warning','missing_person','suspicious_activity','emergency','general') DEFAULT 'general',
  `title` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `location_details` varchar(255) DEFAULT NULL,
  `severity` enum('low','medium','high','critical') DEFAULT 'medium',
  `is_verified` tinyint(1) DEFAULT 0,
  `verified_by` int(11) DEFAULT NULL,
  `views_count` int(11) DEFAULT 0,
  `acknowledgments` int(11) DEFAULT 0,
  `status` enum('active','resolved','false_alarm','expired') DEFAULT 'active',
  `expires_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `group_id` (`group_id`),
  KEY `posted_by` (`posted_by`),
  KEY `alert_type` (`alert_type`),
  KEY `status` (`status`),
  KEY `severity` (`severity`),
  CONSTRAINT `group_alerts_ibfk_1` FOREIGN KEY (`group_id`) REFERENCES `neighborhood_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `group_alerts_ibfk_2` FOREIGN KEY (`posted_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `group_alerts` WRITE;
/*!40000 ALTER TABLE `group_alerts` DISABLE KEYS */;
/*!40000 ALTER TABLE `group_alerts` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `group_media`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `group_media` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) NOT NULL,
  `alert_id` int(11) DEFAULT NULL,
  `uploaded_by` int(11) NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `file_path` varchar(500) NOT NULL,
  `file_type` enum('image','video','document','other') NOT NULL,
  `file_size_bytes` bigint(20) DEFAULT NULL,
  `mime_type` varchar(100) DEFAULT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `is_public` tinyint(1) DEFAULT 1,
  `views_count` int(11) DEFAULT 0,
  `download_count` int(11) DEFAULT 0,
  `status` enum('active','deleted','flagged') DEFAULT 'active',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `group_id` (`group_id`),
  KEY `alert_id` (`alert_id`),
  KEY `uploaded_by` (`uploaded_by`),
  KEY `file_type` (`file_type`),
  KEY `status` (`status`),
  CONSTRAINT `group_media_ibfk_1` FOREIGN KEY (`group_id`) REFERENCES `neighborhood_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `group_media_ibfk_2` FOREIGN KEY (`alert_id`) REFERENCES `group_alerts` (`id`) ON DELETE SET NULL,
  CONSTRAINT `group_media_ibfk_3` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `group_media` WRITE;
/*!40000 ALTER TABLE `group_media` DISABLE KEYS */;
/*!40000 ALTER TABLE `group_media` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `group_members`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `group_members` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `role` enum('member','moderator','admin','founder') DEFAULT 'member',
  `joined_at` datetime DEFAULT current_timestamp(),
  `status` enum('active','inactive','banned') DEFAULT 'active',
  `contribution_score` int(11) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `group_user` (`group_id`,`user_id`),
  KEY `user_id` (`user_id`),
  KEY `group_id` (`group_id`),
  CONSTRAINT `group_members_ibfk_1` FOREIGN KEY (`group_id`) REFERENCES `neighborhood_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `group_members_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `group_members` WRITE;
/*!40000 ALTER TABLE `group_members` DISABLE KEYS */;
/*!40000 ALTER TABLE `group_members` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `helpline_numbers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `helpline_numbers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `name_bn` varchar(100) DEFAULT NULL,
  `number` varchar(20) NOT NULL,
  `category` enum('emergency','womens_rights','domestic_violence','child_protection','legal_aid','medical','mental_health') NOT NULL,
  `description` text DEFAULT NULL,
  `description_bn` text DEFAULT NULL,
  `organization` varchar(255) DEFAULT NULL,
  `is_toll_free` tinyint(1) DEFAULT 1,
  `operating_hours` varchar(50) DEFAULT '24/7',
  `priority` int(11) DEFAULT 10 COMMENT 'Lower = higher priority',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `category` (`category`),
  KEY `priority` (`priority`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `helpline_numbers` WRITE;
/*!40000 ALTER TABLE `helpline_numbers` DISABLE KEYS */;
INSERT INTO `helpline_numbers` VALUES
(1,'National Emergency','জাতীয় জরুরি সেবা','999','emergency','Police, Fire, Ambulance',NULL,NULL,1,'24/7',1,1,'2026-02-15 14:01:49'),
(2,'Women Helpline','নারী ও শিশু সহায়তা','109','womens_rights','Violence against women/children',NULL,NULL,1,'24/7',2,1,'2026-02-15 14:01:49'),
(3,'Government Info','সরকারি তথ্য সেবা','333','emergency','Citizen services and info',NULL,NULL,1,'24/7',3,1,'2026-02-15 14:01:49'),
(4,'Child Helpline','চাইল্ড হেল্পলাইন','1098','child_protection','Child rights and protection',NULL,NULL,1,'24/7',4,1,'2026-02-15 14:01:49'),
(5,'Legal Aid','আইনি সহায়তা','16430','legal_aid','National legal aid services',NULL,NULL,1,'24/7',5,1,'2026-02-15 14:01:49');
/*!40000 ALTER TABLE `helpline_numbers` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `incident_reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `incident_reports` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `category` enum('harassment','assault','theft','vandalism','stalking','cyberbullying','discrimination','other') NOT NULL,
  `severity` enum('low','medium','high','critical') DEFAULT 'medium',
  `status` enum('pending','under_review','investigating','resolved','closed','disputed') DEFAULT 'pending',
  `location_name` varchar(255) DEFAULT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `incident_date` datetime DEFAULT NULL,
  `reported_date` datetime DEFAULT current_timestamp(),
  `updated_date` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `resolved_at` datetime DEFAULT NULL,
  `is_anonymous` tinyint(1) DEFAULT 0,
  `is_public` tinyint(1) DEFAULT 0,
  `evidence_files` text DEFAULT NULL,
  `witness_count` int(11) DEFAULT 0,
  `response_time_minutes` int(11) DEFAULT NULL,
  `assigned_to` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `assigned_to` (`assigned_to`),
  KEY `user_id` (`user_id`),
  KEY `category` (`category`),
  KEY `status` (`status`),
  KEY `severity` (`severity`),
  KEY `incident_date` (`incident_date`),
  KEY `reported_date` (`reported_date`),
  KEY `location_name` (`location_name`(100)),
  KEY `latitude` (`latitude`,`longitude`),
  KEY `idx_status_resolved` (`status`,`resolved_at`),
  KEY `idx_user_status` (`user_id`,`status`),
  KEY `idx_date_status` (`incident_date`,`status`),
  KEY `idx_ir_user_status` (`user_id`,`status`),
  KEY `idx_ir_geo` (`latitude`,`longitude`),
  KEY `idx_ir_category_date` (`category`,`reported_date`),
  KEY `idx_ir_status_severity` (`status`,`severity`),
  KEY `idx_ir_reported_date` (`reported_date`),
  KEY `idx_ir_incident_date` (`incident_date`),
  KEY `idx_ir_anonymous` (`is_anonymous`),
  FULLTEXT KEY `ft_report_search` (`title`,`description`,`location_name`),
  CONSTRAINT `incident_reports_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `incident_reports_ibfk_2` FOREIGN KEY (`assigned_to`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=101 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `incident_reports` WRITE;
/*!40000 ALTER TABLE `incident_reports` DISABLE KEYS */;
/*!40000 ALTER TABLE `incident_reports` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `after_incident_insert` AFTER INSERT ON `incident_reports` FOR EACH ROW BEGIN
    IF NEW.location_name IS NOT NULL AND NEW.latitude IS NOT NULL AND NEW.longitude IS NOT NULL THEN
        CALL update_incident_zone(
            NEW.location_name,
            COALESCE(NEW.address, NEW.location_name),
            NEW.latitude,
            NEW.longitude,
            COALESCE(NEW.incident_date, NOW())
        );
    END IF;
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `tr_incident_reports_after_insert_audit` AFTER INSERT ON `incident_reports` FOR EACH ROW BEGIN
  INSERT INTO `audit_logs` (`user_id`, `action`, `table_name`, `record_id`, `old_values`, `new_values`, `created_at`)
  VALUES (NEW.user_id, 'INSERT', 'incident_reports', NEW.id, NULL,
          JSON_OBJECT('status', NEW.status, 'severity', NEW.severity, 'assigned_to', NEW.assigned_to),
          NOW());
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER `trg_after_report_insert` AFTER INSERT ON incident_reports FOR EACH ROW INSERT INTO notifications (user_id, title, message, type, action_url, created_at)
        SELECT id, 'New Incident Report', CONCAT('New ', NEW.category, ' report'), 'report_update', CONCAT('view_report.php?id=', NEW.id), NOW() FROM users WHERE is_admin = 1 AND is_active = 1 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `tr_incident_reports_after_update_audit` AFTER UPDATE ON `incident_reports` FOR EACH ROW BEGIN
  INSERT INTO `audit_logs` (`user_id`, `action`, `table_name`, `record_id`, `old_values`, `new_values`, `created_at`)
  VALUES (NEW.user_id, 'UPDATE', 'incident_reports', NEW.id,
          JSON_OBJECT('status', OLD.status, 'severity', OLD.severity, 'assigned_to', OLD.assigned_to),
          JSON_OBJECT('status', NEW.status, 'severity', NEW.severity, 'assigned_to', NEW.assigned_to),
          NOW());
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER `trg_after_report_status_update` AFTER UPDATE ON incident_reports FOR EACH ROW INSERT INTO notifications (user_id, title, message, type, action_url, created_at)
        SELECT NEW.user_id, 'Report Status Updated', CONCAT('Your report is now: ', REPLACE(NEW.status, '_', ' ')), 'report_update', CONCAT('view_report.php?id=', NEW.id), NOW() FROM DUAL WHERE OLD.status != NEW.status 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `tr_incident_reports_after_delete_audit` AFTER DELETE ON `incident_reports` FOR EACH ROW BEGIN
  INSERT INTO `audit_logs` (`user_id`, `action`, `table_name`, `record_id`, `old_values`, `new_values`, `created_at`)
  VALUES (OLD.user_id, 'DELETE', 'incident_reports', OLD.id,
          JSON_OBJECT('status', OLD.status, 'severity', OLD.severity, 'assigned_to', OLD.assigned_to),
          NULL,
          NOW());
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `incident_zones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `incident_zones` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `zone_name` varchar(255) NOT NULL,
  `area_name` varchar(255) NOT NULL,
  `latitude` decimal(10,8) NOT NULL,
  `longitude` decimal(11,8) NOT NULL,
  `location` point NOT NULL,
  `report_count` int(11) DEFAULT 0,
  `zone_status` enum('safe','moderate','unsafe') DEFAULT 'safe',
  `last_incident_date` datetime DEFAULT NULL,
  `first_incident_date` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_zone` (`zone_name`,`area_name`),
  SPATIAL KEY `idx_location` (`location`),
  KEY `idx_status` (`zone_status`),
  KEY `idx_report_count` (`report_count`)
) ENGINE=InnoDB AUTO_INCREMENT=116 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `incident_zones` WRITE;
/*!40000 ALTER TABLE `incident_zones` DISABLE KEYS */;
INSERT INTO `incident_zones` VALUES
(1,'Dhaka Metropolitan Area','Dhaka, Bangladesh',23.70158186,90.42591610,0xE61000000101000000BC7DB1529C965640E35C9A8D5BBB3740,1,'safe','2026-01-24 12:53:59','2026-02-04 13:02:25','2026-02-15 14:15:54','2026-02-15 14:15:54'),
(101,'Dhanmondi Lake Area','Dhanmondi, Dhaka',23.74800000,90.37800000,0xE61000000101000000D578E92631985640736891ED7CBF3740,12,'moderate','2026-02-13 21:11:48','2026-01-16 21:11:48','2026-02-15 15:11:48','2026-02-15 15:11:48'),
(102,'Mirpur 10 Junction','Mirpur 10, Dhaka',23.80700000,90.36900000,0xE61000000101000000560E2DB29D9756403BDF4F8D97CE3740,8,'moderate','2026-02-10 21:11:48','2026-01-01 21:11:48','2026-02-15 15:11:48','2026-02-15 15:11:48'),
(103,'Uttara Sector 3','Uttara, Dhaka',23.86300000,90.39700000,0xE61000000101000000C520B07268995640B0726891EDDC3740,4,'safe','2026-02-05 21:11:48','2025-12-17 21:11:48','2026-02-15 15:11:48','2026-02-15 15:11:48'),
(104,'Gulshan 2 Circle','Gulshan 2, Dhaka',23.79250000,90.41620000,0xE6100000010100000018265305A39A56407B14AE47E1CA3740,3,'safe','2026-01-31 21:11:48','2025-11-17 21:11:48','2026-02-15 15:11:48','2026-02-15 15:11:48'),
(105,'Mohammadpur Town Hall','Mohammadpur, Dhaka',23.75950000,90.36800000,0xE61000000101000000643BDF4F8D975640DF4F8D976EC23740,6,'moderate','2026-02-12 21:11:48','2026-01-26 21:11:48','2026-02-15 15:11:48','2026-02-15 15:11:48'),
(106,'Farmgate Bus Stand','Farmgate, Dhaka',23.75400000,90.38800000,0xE6100000010100000046B6F3FDD49856401B2FDD2406C13740,15,'unsafe','2026-02-14 21:11:48','2026-01-21 21:11:48','2026-02-15 15:11:48','2026-02-15 15:11:48'),
(107,'Badda Madani Avenue','Badda, Dhaka',23.79800000,90.45000000,0xE61000000101000000CDCCCCCCCC9C56403F355EBA49CC3740,5,'safe','2026-02-08 21:11:48','2026-01-06 21:11:48','2026-02-15 15:11:48','2026-02-15 15:11:48'),
(108,'Panthapath Bashundhara','Panthapath, Dhaka',23.75100000,90.39100000,0xE610000001010000001B2FDD2406995640C74B378941C03740,7,'moderate','2026-02-11 21:11:48','2026-01-11 21:11:48','2026-02-15 15:11:48','2026-02-15 15:11:48'),
(109,'Tejgaon Industrial','Tejgaon, Dhaka',23.76000000,90.39000000,0xE61000000101000000295C8FC2F5985640C3F5285C8FC23740,9,'moderate','2026-02-09 21:11:48','2025-12-27 21:11:48','2026-02-15 15:11:48','2026-02-15 15:11:48'),
(110,'Kamalapur Rail Station Night','Kamalapur, Dhaka',23.72950000,90.42700000,0xE6100000010100000017D9CEF7539B5640986E1283C0BA3740,22,'unsafe','2026-02-14 23:30:00','2025-11-20 22:00:00','2026-02-15 15:39:42','2026-02-15 15:39:42'),
(111,'Gabtoli Bus Terminal Late Night','Gabtoli, Dhaka',23.76800000,90.35500000,0xE610000001010000001F85EB51B8965640F853E3A59BC43740,18,'unsafe','2026-02-13 01:15:00','2025-12-01 00:30:00','2026-02-15 15:39:42','2026-02-15 15:39:42'),
(112,'Jatrabari Crossing','Jatrabari, Dhaka',23.71800000,90.43500000,0xE61000000101000000A4703D0AD79B56402B8716D9CEB73740,14,'unsafe','2026-02-12 21:45:00','2026-01-05 20:00:00','2026-02-15 15:39:42','2026-02-15 15:39:42'),
(113,'Karwan Bazar Night Market','Karwan Bazar, Dhaka',23.75200000,90.39000000,0xE61000000101000000295C8FC2F59856408D976E1283C03740,12,'unsafe','2026-02-11 23:00:00','2026-01-15 22:30:00','2026-02-15 15:39:42','2026-02-15 15:39:42'),
(114,'Demra Bus Stand Area','Demra, Dhaka',23.71000000,90.44500000,0xE6100000010100000014AE47E17A9C5640F6285C8FC2B53740,11,'unsafe','2026-02-10 22:20:00','2026-01-20 21:00:00','2026-02-15 15:39:42','2026-02-15 15:39:42');
/*!40000 ALTER TABLE `incident_zones` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `leaf_nodes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `leaf_nodes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `category` varchar(100) NOT NULL,
  `latitude` decimal(10,8) NOT NULL,
  `longitude` decimal(11,8) NOT NULL,
  `location` point NOT NULL,
  `safety_score` decimal(3,1) NOT NULL DEFAULT 5.0,
  `status` enum('safe','moderate','unsafe') NOT NULL DEFAULT 'moderate',
  `description` text DEFAULT NULL,
  `address` varchar(500) DEFAULT NULL,
  `contact` varchar(50) DEFAULT NULL,
  `hours` varchar(100) DEFAULT NULL,
  `amenities` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`amenities`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_category` (`category`),
  KEY `idx_status` (`status`),
  KEY `idx_safety_score` (`safety_score`),
  KEY `idx_created_at` (`created_at`),
  SPATIAL KEY `idx_location` (`location`),
  KEY `idx_category_status` (`category`,`status`),
  KEY `idx_safety_status` (`safety_score`,`status`)
) ENGINE=InnoDB AUTO_INCREMENT=140 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `leaf_nodes` WRITE;
/*!40000 ALTER TABLE `leaf_nodes` DISABLE KEYS */;
INSERT INTO `leaf_nodes` VALUES
(1,'Dhanmondi Metro Station','transportation',23.75050000,90.38550000,0xE61000000101000000E9263108AC985640E3A59BC420C03740,4.8,'safe',NULL,'Mirpur Road, Dhaka',NULL,NULL,NULL,'2026-02-15 14:19:40','2026-02-15 14:19:40'),
(2,'Bashundhara City Shopping Mall','shopping_mall',23.75110000,90.39080000,0xE61000000101000000B7D100DE029956408E06F01648C03740,4.7,'safe',NULL,'Panthapath, Dhaka',NULL,NULL,NULL,'2026-02-15 14:19:40','2026-02-15 14:19:40'),
(3,'Ramna Park Main Gate','park',23.73710000,90.40100000,0xE610000001010000008B6CE7FBA9995640B1E1E995B2BC3740,4.2,'moderate',NULL,'Ramna, Dhaka',NULL,NULL,NULL,'2026-02-15 14:19:40','2026-02-15 14:19:40'),
(4,'Jamuna Future Park','shopping_mall',23.81350000,90.42420000,0xE61000000101000000A5BDC117269B5640C74B378941D03740,4.8,'safe',NULL,'Pragati Sarani, Dhaka',NULL,NULL,NULL,'2026-02-15 14:19:40','2026-02-15 14:19:40'),
(5,'TSC, Dhaka University','education',23.73310000,90.39650000,0xE610000001010000004C3789416099564096B20C71ACBB3740,4.5,'safe',NULL,'Nilkhet Road, Dhaka',NULL,NULL,NULL,'2026-02-15 14:19:40','2026-02-15 14:19:40'),
(6,'Dhanmondi Rd 2 ATM','other',23.74520000,90.37520000,0xE61000000101000000645DDC4603985640ADFA5C6DC5BE3740,4.2,'safe',NULL,'Dhanmondi Rd 2, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(7,'Dhanmondi Rd 4 Shop','other',23.74480000,90.37680000,0xE610000001010000008048BF7D1D985640910F7A36ABBE3740,4.3,'safe',NULL,'Dhanmondi Rd 4, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(8,'Dhanmondi Rd 8 Park','park',23.74420000,90.37820000,0xE6100000010100000039D6C56D34985640E6AE25E483BE3740,4.5,'safe',NULL,'Dhanmondi Rd 8, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(9,'Dhanmondi Rd 12 Bus Stop','transportation',23.74380000,90.37950000,0xE610000001010000003F355EBA49985640CAC342AD69BE3740,4.0,'moderate',NULL,'Dhanmondi Rd 12, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(10,'Dhanmondi Rd 16 Market','other',23.74320000,90.38080000,0xE610000001010000004694F6065F9856402063EE5A42BE3740,4.1,'safe',NULL,'Dhanmondi Rd 16, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(11,'Mirpur 1 Crossing','transportation',23.80120000,90.36220000,0xE610000001010000001EA7E8482E975640228E75711BCD3740,4.0,'moderate',NULL,'Mirpur 1, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(12,'Mirpur 2 Market','other',23.80200000,90.36350000,0xE6100000010100000025068195439756405A643BDF4FCD3740,4.2,'safe',NULL,'Mirpur 2, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(13,'Mirpur 6 Bus Stand','transportation',23.80280000,90.36480000,0xE610000001010000002C6519E258975640933A014D84CD3740,3.9,'moderate',NULL,'Mirpur 6, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(14,'Mirpur 10 Market','other',23.80350000,90.36600000,0xE610000001010000008195438B6C97564004560E2DB2CD3740,4.3,'safe',NULL,'Mirpur 10, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(15,'Mirpur 12 Park','park',23.80420000,90.36720000,0xE61000000101000000D6C56D348097564076711B0DE0CD3740,4.1,'safe',NULL,'Mirpur 12, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(16,'Uttara Sector 1 Gate','transportation',23.85800000,90.39200000,0xE610000001010000000C022B8716995640CFF753E3A5DB3740,4.6,'safe',NULL,'Uttara Sector 1, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(17,'Uttara Sector 2 Market','other',23.85880000,90.39350000,0xE6100000010100000077BE9F1A2F99564007CE1951DADB3740,4.5,'safe',NULL,'Uttara Sector 2, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(18,'Uttara Sector 4 Park','park',23.85950000,90.39480000,0xE610000001010000007E1D38674499564079E9263108DC3740,4.7,'safe',NULL,'Uttara Sector 4, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(19,'Uttara Sector 5 Bus','transportation',23.86020000,90.39600000,0xE61000000101000000D34D621058995640EA04341136DC3740,4.4,'safe',NULL,'Uttara Sector 5, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(20,'Uttara Sector 7 ATM','other',23.86100000,90.39720000,0xE61000000101000000287E8CB96B99564023DBF97E6ADC3740,4.5,'safe',NULL,'Uttara Sector 7, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(21,'Gulshan 1 Circle','transportation',23.77800000,90.41000000,0xE610000001010000000AD7A3703D9A5640BA490C022BC73740,4.8,'safe',NULL,'Gulshan 1, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(22,'Gulshan 2 Lake Side','park',23.79200000,90.41500000,0xE61000000101000000C3F5285C8F9A5640986E1283C0CA3740,4.7,'safe',NULL,'Gulshan 2, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(23,'Banani 11 Market','other',23.78600000,90.40500000,0xE6100000010100000052B81E85EB995640F0A7C64B37C93740,4.6,'safe',NULL,'Banani 11, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(24,'Banani C Block','other',23.78700000,90.40650000,0xE61000000101000000BC749318049A5640B6F3FDD478C93740,4.5,'safe',NULL,'Banani C Block, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(25,'Mohakhali Bus Stand','transportation',23.77850000,90.37250000,0xE61000000101000000A4703D0AD79756409EEFA7C64BC73740,4.1,'moderate',NULL,'Mohakhali, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(26,'Farmgate Flyover','transportation',23.75300000,90.38600000,0xE6100000010100000062105839B498564054E3A59BC4C03740,4.0,'moderate',NULL,'Farmgate, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(27,'Kawran Bazar','other',23.75100000,90.38400000,0xE610000001010000007F6ABC7493985640C74B378941C03740,3.8,'moderate',NULL,'Kawran Bazar, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(28,'Paltan Crossing','transportation',23.73000000,90.41200000,0xE61000000101000000EE7C3F355E9A56407B14AE47E1BA3740,3.9,'moderate',NULL,'Paltan, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(29,'Motijheel CA','other',23.72500000,90.41800000,0xE61000000101000000986E1283C09A56409A99999999B93740,4.0,'moderate',NULL,'Motijheel, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(30,'Badda Link Road','transportation',23.79500000,90.43800000,0xE6100000010100000079E92631089C5640EC51B81E85CB3740,4.3,'safe',NULL,'Badda, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(31,'Rampura Bridge','transportation',23.76200000,90.42500000,0xE6100000010100000033333333339B5640508D976E12C33740,4.2,'moderate',NULL,'Rampura, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(32,'Malibagh Chowdhury','other',23.75800000,90.43000000,0xE61000000101000000EC51B81E859B5640355EBA490CC23740,4.1,'moderate',NULL,'Malibagh, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(33,'Khilgaon Taltola','other',23.75200000,90.43500000,0xE61000000101000000A4703D0AD79B56408D976E1283C03740,4.0,'moderate',NULL,'Khilgaon, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(34,'Shyamoli Square','transportation',23.77500000,90.36800000,0xE61000000101000000643BDF4F8D9756406666666666C63740,4.2,'moderate',NULL,'Shyamoli, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(35,'Adabor Bus Stand','transportation',23.74700000,90.36500000,0xE610000001010000008FC2F5285C975640AC1C5A643BBF3740,4.1,'moderate',NULL,'Adabor, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(36,'Mohammadpur Town','other',23.76000000,90.36700000,0xE61000000101000000736891ED7C975640C3F5285C8FC23740,4.2,'moderate',NULL,'Mohammadpur, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(37,'Agargaon Taltola','transportation',23.77700000,90.37500000,0xE610000001010000000000000000985640F4FDD478E9C63740,4.3,'safe',NULL,'Agargaon, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(38,'Sher-e-Bangla Nagar','other',23.78200000,90.38000000,0xE61000000101000000B81E85EB51985640D578E92631C83740,4.4,'safe',NULL,'Sher-e-Bangla Nagar, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(39,'Tejgaon Industrial','other',23.76400000,90.38800000,0xE6100000010100000046B6F3FDD4985640DD24068195C33740,3.9,'moderate',NULL,'Tejgaon, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(40,'Karwan Bazar','other',23.75200000,90.39000000,0xE61000000101000000295C8FC2F59856408D976E1283C03740,3.8,'moderate',NULL,'Karwan Bazar, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(41,'Shahbagh Crossing','transportation',23.73700000,90.39500000,0xE61000000101000000E17A14AE47995640E9263108ACBC3740,4.4,'moderate',NULL,'Shahbagh, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(42,'Nilkhet Market','other',23.73200000,90.39800000,0xE61000000101000000B6F3FDD47899564008AC1C5A64BB3740,4.0,'moderate',NULL,'Nilkhet, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(43,'New Market','other',23.73000000,90.40100000,0xE610000001010000008B6CE7FBA99956407B14AE47E1BA3740,4.2,'moderate',NULL,'New Market, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(44,'Azimpur Gate','transportation',23.72600000,90.40400000,0xE6100000010100000060E5D022DB99564060E5D022DBB93740,4.1,'moderate',NULL,'Azimpur, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(45,'Bashundhara Gate','transportation',23.81500000,90.42000000,0xE610000001010000007B14AE47E19A5640713D0AD7A3D03740,4.5,'safe',NULL,'Bashundhara, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(46,'Kuratoli Intersection','transportation',23.82000000,90.42800000,0xE6100000010100000008AC1C5A649B564052B81E85EBD13740,4.4,'safe',NULL,'Kuratoli, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(47,'NATORE Bus Stand','transportation',23.75000000,90.38200000,0xE610000001010000009CC420B0729856400000000000C03740,3.9,'moderate',NULL,'Farmgate, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(48,'Gabtoli Bus Terminal','transportation',23.76800000,90.35500000,0xE610000001010000001F85EB51B8965640F853E3A59BC43740,3.7,'moderate',NULL,'Gabtoli, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(49,'Mohammadpur Bus Stand','transportation',23.76100000,90.36600000,0xE610000001010000008195438B6C975640894160E5D0C23740,4.1,'moderate',NULL,'Mohammadpur, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(50,'Jatrabari Crossing','transportation',23.71800000,90.43500000,0xE61000000101000000A4703D0AD79B56402B8716D9CEB73740,3.8,'moderate',NULL,'Jatrabari, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(51,'Demra Bus Stand','transportation',23.71000000,90.44500000,0xE6100000010100000014AE47E17A9C5640F6285C8FC2B53740,3.9,'moderate',NULL,'Demra, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(52,'Pallabi Market','other',23.81200000,90.35800000,0xE61000000101000000F4FDD478E99656401D5A643BDFCF3740,4.0,'moderate',NULL,'Pallabi, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(53,'Kalshi Metro Area','transportation',23.82500000,90.37200000,0xE610000001010000002B8716D9CE9756403333333333D33740,4.4,'safe',NULL,'Kalshi, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(54,'Bashundhara R/A Block A','other',23.81800000,90.42200000,0xE610000001010000005EBA490C029B5640C520B07268D13740,4.6,'safe',NULL,'Bashundhara R/A, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(55,'Bashundhara R/A Block B','other',23.81900000,90.42400000,0xE610000001010000004260E5D0229B56408B6CE7FBA9D13740,4.5,'safe',NULL,'Bashundhara R/A, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(56,'Baridhara DOHS','other',23.80200000,90.42000000,0xE610000001010000007B14AE47E19A56405A643BDF4FCD3740,4.8,'safe',NULL,'Baridhara, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(57,'Niketon Gulshan','other',23.79000000,90.41200000,0xE61000000101000000EE7C3F355E9A56400AD7A3703DCA3740,4.6,'safe',NULL,'Niketon, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(58,'Badda H block','other',23.78800000,90.43200000,0xE61000000101000000CFF753E3A59B56407D3F355EBAC93740,4.4,'safe',NULL,'Badda, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(59,'Badda Gulshan Link','transportation',23.79200000,90.43500000,0xE61000000101000000A4703D0AD79B5640986E1283C0CA3740,4.5,'safe',NULL,'Badda, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(60,'Shantinagar','other',23.74000000,90.40800000,0xE61000000101000000273108AC1C9A56403D0AD7A370BD3740,4.0,'moderate',NULL,'Shantinagar, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(61,'Moghbazar','other',23.74500000,90.41500000,0xE61000000101000000C3F5285C8F9A56401F85EB51B8BE3740,4.1,'moderate',NULL,'Moghbazar, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(62,'Wireless Gate','transportation',23.74800000,90.41800000,0xE61000000101000000986E1283C09A5640736891ED7CBF3740,4.2,'moderate',NULL,'Wireless, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(63,'Baily Road','other',23.73500000,90.40500000,0xE6100000010100000052B81E85EB9956405C8FC2F528BC3740,4.1,'moderate',NULL,'Baily Road, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(64,'Green Road','other',23.74200000,90.39200000,0xE610000001010000000C022B8716995640CBA145B6F3BD3740,4.2,'safe',NULL,'Green Road, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(65,'Panthapath Signal','transportation',23.75050000,90.38950000,0xE61000000101000000B0726891ED985640E3A59BC420C03740,4.3,'safe',NULL,'Panthapath, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(66,'Russel Square','park',23.74350000,90.38650000,0xE61000000101000000DBF97E6ABC9856407593180456BE3740,4.4,'safe',NULL,'Dhanmondi, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(67,'Satmasjid Road','other',23.73800000,90.37800000,0xE61000000101000000D578E92631985640B0726891EDBC3740,4.2,'moderate',NULL,'Dhanmondi, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(68,'Kalabagan','other',23.74650000,90.38250000,0xE6100000010100000014AE47E17A985640C976BE9F1ABF3740,4.3,'safe',NULL,'Kalabagan, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(69,'Elephant Road','other',23.73400000,90.39850000,0xE610000001010000002FDD24068199564096438B6CE7BB3740,4.1,'moderate',NULL,'Elephant Road, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(70,'Science Lab','other',23.73650000,90.39650000,0xE610000001010000004C37894160995640068195438BBC3740,4.3,'safe',NULL,'Science Lab, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(71,'Mirpur Road 1','transportation',23.75250000,90.38450000,0xE61000000101000000F853E3A59B985640713D0AD7A3C03740,4.2,'moderate',NULL,'Mirpur Road, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(72,'Mirpur Road 2','transportation',23.75500000,90.38300000,0xE610000001010000008D976E1283985640E17A14AE47C13740,4.1,'moderate',NULL,'Mirpur Road, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(73,'Asad Gate','transportation',23.75600000,90.37900000,0xE61000000101000000C74B378941985640A8C64B3789C13740,4.2,'moderate',NULL,'Asad Gate, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(74,'College Gate','transportation',23.73250000,90.40200000,0xE610000001010000007D3F355EBA995640EC51B81E85BB3740,4.2,'moderate',NULL,'College Gate, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(75,'Dhanmondi 15','other',23.74100000,90.38100000,0xE61000000101000000AAF1D24D6298564004560E2DB2BD3740,4.4,'safe',NULL,'Dhanmondi 15, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(76,'Dhanmondi 27 Area','other',23.74450000,90.37950000,0xE610000001010000003F355EBA499856403BDF4F8D97BE3740,4.5,'safe',NULL,'Dhanmondi 27, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(77,'Dhanmondi 32 Lake','park',23.74700000,90.37750000,0xE610000001010000005C8FC2F528985640AC1C5A643BBF3740,4.6,'safe',NULL,'Dhanmondi 32, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(78,'Shishu Park','park',23.74900000,90.39000000,0xE61000000101000000295C8FC2F598564039B4C876BEBF3740,4.5,'safe',NULL,'Dhanmondi, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(79,'Sobhanbag','other',23.75400000,90.37200000,0xE610000001010000002B8716D9CE9756401B2FDD2406C13740,4.2,'safe',NULL,'Sobhanbag, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(80,'Monipur','other',23.75700000,90.37400000,0xE610000001010000000E2DB29DEF9756406F1283C0CAC13740,4.1,'moderate',NULL,'Monipur, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(81,'Shewrapara','other',23.77100000,90.37000000,0xE6100000010100000048E17A14AE9756404C37894160C53740,4.2,'moderate',NULL,'Shewrapara, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(82,'Kazupara','other',23.77400000,90.36800000,0xE61000000101000000643BDF4F8D975640A01A2FDD24C63740,4.1,'moderate',NULL,'Kazupara, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(83,'Mirpur 14','other',23.80500000,90.36900000,0xE61000000101000000560E2DB29D975640AE47E17A14CE3740,4.2,'safe',NULL,'Mirpur 14, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(84,'Mirpur 14 Bus','transportation',23.80550000,90.36950000,0xE61000000101000000CFF753E3A597564091ED7C3F35CE3740,4.0,'moderate',NULL,'Mirpur 14, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(85,'Uttara Sector 6','other',23.86050000,90.39850000,0xE610000001010000002FDD2406819956403F355EBA49DC3740,4.5,'safe',NULL,'Uttara Sector 6, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(86,'Uttara Sector 8','other',23.86150000,90.39950000,0xE6100000010100000021B0726891995640068195438BDC3740,4.6,'safe',NULL,'Uttara Sector 8, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(87,'Uttara Sector 10','other',23.86250000,90.40050000,0xE610000001010000001283C0CAA1995640CDCCCCCCCCDC3740,4.5,'safe',NULL,'Uttara Sector 10, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(88,'Uttara Sector 12','other',23.86350000,90.40150000,0xE6100000010100000004560E2DB2995640931804560EDD3740,4.6,'safe',NULL,'Uttara Sector 12, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(89,'Uttara Sector 14','other',23.86450000,90.40250000,0xE61000000101000000F6285C8FC29956405A643BDF4FDD3740,4.5,'safe',NULL,'Uttara Sector 14, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(90,'Gulshan 1 Block A','other',23.77900000,90.41100000,0xE61000000101000000FCA9F1D24D9A56408195438B6CC73740,4.7,'safe',NULL,'Gulshan 1, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(91,'Gulshan 1 Block B','other',23.77950000,90.41150000,0xE6100000010100000075931804569A5640643BDF4F8DC73740,4.8,'safe',NULL,'Gulshan 1, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(92,'Gulshan 2 Block C','other',23.79300000,90.41650000,0xE610000001010000002DB29DEFA79A56405EBA490C02CB3740,4.7,'safe',NULL,'Gulshan 2, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(93,'Gulshan 2 Block D','other',23.79350000,90.41700000,0xE61000000101000000A69BC420B09A56404260E5D022CB3740,4.6,'safe',NULL,'Gulshan 2, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(94,'Banani Block A','other',23.78650000,90.40550000,0xE61000000101000000CBA145B6F3995640D34D621058C93740,4.6,'safe',NULL,'Banani, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(95,'Banani Block B','other',23.78750000,90.40650000,0xE61000000101000000BC749318049A56409A99999999C93740,4.5,'safe',NULL,'Banani, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(96,'Badda A Block','other',23.78600000,90.43100000,0xE61000000101000000DD240681959B5640F0A7C64B37C93740,4.4,'safe',NULL,'Badda, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(97,'Badda B Block','other',23.78700000,90.43200000,0xE61000000101000000CFF753E3A59B5640B6F3FDD478C93740,4.5,'safe',NULL,'Badda, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(98,'Rampura Bazar','other',23.76100000,90.42400000,0xE610000001010000004260E5D0229B5640894160E5D0C23740,4.1,'moderate',NULL,'Rampura, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(99,'Rampura Bridge North','transportation',23.76250000,90.42550000,0xE61000000101000000AC1C5A643B9B56403333333333C33740,4.2,'moderate',NULL,'Rampura, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(100,'Bashabo','other',23.72800000,90.42800000,0xE6100000010100000008AC1C5A649B5640EE7C3F355EBA3740,3.9,'moderate',NULL,'Bashabo, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(101,'Kodomtoli','other',23.72200000,90.43200000,0xE61000000101000000CFF753E3A59B564046B6F3FDD4B83740,3.8,'moderate',NULL,'Kodomtoli, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(102,'Sutrapur','other',23.71600000,90.42000000,0xE610000001010000007B14AE47E19A56409EEFA7C64BB73740,3.7,'moderate',NULL,'Sutrapur, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(103,'Lalbagh','other',23.71200000,90.40800000,0xE61000000101000000273108AC1C9A564083C0CAA145B63740,3.9,'moderate',NULL,'Lalbagh, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(104,'Chawkbazar','other',23.70800000,90.41200000,0xE61000000101000000EE7C3F355E9A56406891ED7C3FB53740,3.8,'moderate',NULL,'Chawkbazar, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(105,'Saidabad','other',23.72000000,90.43800000,0xE6100000010100000079E92631089C5640B81E85EB51B83740,3.9,'moderate',NULL,'Saidabad, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(106,'Matuail','transportation',23.70500000,90.44800000,0xE61000000101000000E9263108AC9C564014AE47E17AB43740,3.8,'moderate',NULL,'Matuail, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(107,'Signboard','transportation',23.69800000,90.45200000,0xE61000000101000000B0726891ED9C5640A69BC420B0B23740,3.7,'moderate',NULL,'Signboard, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(108,'Badda C Block','other',23.78800000,90.43300000,0xE61000000101000000C1CAA145B69B56407D3F355EBAC93740,4.4,'safe',NULL,'Badda, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(109,'Panthapath Square','other',23.75150000,90.39050000,0xE61000000101000000A245B6F3FD985640AAF1D24D62C03740,4.3,'safe',NULL,'Panthapath, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(110,'Dhanmondi 5A','other',23.74400000,90.37700000,0xE61000000101000000E3A59BC4209856405839B4C876BE3740,4.4,'safe',NULL,'Dhanmondi, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(111,'Mirpur 11','other',23.80380000,90.36650000,0xE61000000101000000FA7E6ABC74975640598638D6C5CD3740,4.2,'safe',NULL,'Mirpur 11, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(112,'Uttara Sector 9','other',23.86200000,90.40000000,0xE610000001010000009A99999999995640E9263108ACDC3740,4.5,'safe',NULL,'Uttara Sector 9, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(113,'Gulshan Avenue','transportation',23.78100000,90.41300000,0xE61000000101000000DF4F8D976E9A56400E2DB29DEFC73740,4.7,'safe',NULL,'Gulshan, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(114,'Banani Club','other',23.78850000,90.40800000,0xE61000000101000000273108AC1C9A564060E5D022DBC93740,4.6,'safe',NULL,'Banani, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(115,'Shyamoli 10','other',23.77450000,90.36750000,0xE61000000101000000EC51B81E8597564083C0CAA145C63740,4.2,'moderate',NULL,'Shyamoli, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(116,'Tejgaon Link Road','transportation',23.76500000,90.38900000,0xE6100000010100000037894160E5985640A4703D0AD7C33740,4.0,'moderate',NULL,'Tejgaon, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(117,'Mohakhali Flyover','transportation',23.77900000,90.37300000,0xE610000001010000001D5A643BDF9756408195438B6CC73740,4.2,'moderate',NULL,'Mohakhali, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(118,'Nilkhet Corner','other',23.73300000,90.39750000,0xE610000001010000003D0AD7A370995640CFF753E3A5BB3740,4.1,'moderate',NULL,'Nilkhet, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(119,'Dhanmondi 2A','other',23.74550000,90.37550000,0xE6100000010100000079E9263108985640022B8716D9BE3740,4.3,'safe',NULL,'Dhanmondi, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(120,'Mirpur 3 Market','other',23.80150000,90.36280000,0xE6100000010100000048BF7D1D3897564077BE9F1A2FCD3740,4.1,'moderate',NULL,'Mirpur 3, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(121,'Uttara J block','other',23.85750000,90.39150000,0xE61000000101000000931804560E995640EC51B81E85DB3740,4.6,'safe',NULL,'Uttara, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(122,'Gulshan 2 North','other',23.79400000,90.41750000,0xE610000001010000001F85EB51B89A56402506819543CB3740,4.6,'safe',NULL,'Gulshan 2, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(123,'Bashundhara Block C','other',23.82000000,90.42600000,0xE6100000010100000025068195439B564052B81E85EBD13740,4.5,'safe',NULL,'Bashundhara, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(124,'Farmgate South','other',23.75250000,90.38700000,0xE6100000010100000054E3A59BC4985640713D0AD7A3C03740,4.0,'moderate',NULL,'Farmgate, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(125,'Dhanmondi 9','other',23.74350000,90.37850000,0xE610000001010000004E621058399856407593180456BE3740,4.4,'safe',NULL,'Dhanmondi 9, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(126,'Mirpur 7','other',23.80300000,90.36520000,0xE61000000101000000F31FD26F5F97564021B0726891CD3740,4.1,'moderate',NULL,'Mirpur 7, Dhaka',NULL,NULL,NULL,'2026-02-15 15:11:06','2026-02-15 15:11:06'),
(127,'Uttara North Metro Station','transportation',23.87000000,90.39800000,0xE61000000101000000B6F3FDD4789956401F85EB51B8DE3740,4.9,'safe','MRT Line 6 - North end','Uttara Sector 15, Dhaka',NULL,'6AM-10PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(128,'Farmgate Metro Station','transportation',23.75450000,90.38750000,0xE61000000101000000CDCCCCCCCC985640FED478E926C13740,4.3,'moderate','MRT Line 6 - Central','Farmgate, Dhaka',NULL,'6AM-10PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(129,'Agargaon Metro Station','transportation',23.77700000,90.37700000,0xE61000000101000000E3A59BC420985640F4FDD478E9C63740,4.6,'safe','MRT Line 6','Agargaon, Dhaka',NULL,'6AM-10PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(130,'Shahbagh Metro Station','transportation',23.73800000,90.39700000,0xE61000000101000000C520B07268995640B0726891EDBC3740,4.4,'moderate','MRT Line 6','Shahbagh, Dhaka',NULL,'6AM-10PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(131,'Farmgate Bus Stand','transportation',23.75400000,90.38800000,0xE6100000010100000046B6F3FDD49856401B2FDD2406C13740,3.8,'moderate','Main bus interchange','Farmgate, Dhaka',NULL,'24/7',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(132,'Mirpur 10 Bus Stand','transportation',23.80650000,90.36900000,0xE61000000101000000560E2DB29D9756405839B4C876CE3740,4.2,'moderate','Mirpur route buses','Mirpur 10, Dhaka',NULL,'5AM-11PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(133,'Gulshan 2 Lake Park','park',23.79500000,90.41800000,0xE61000000101000000986E1283C09A5640EC51B81E85CB3740,4.7,'safe','Lakeside walking path','Gulshan 2, Dhaka',NULL,'6AM-8PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(134,'Suhrawardy Udyan','park',23.73600000,90.39600000,0xE61000000101000000D34D62105899564023DBF97E6ABC3740,4.5,'safe','Historic park, well-lit','Shahbagh, Dhaka',NULL,'6AM-9PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(135,'Banani Lake','park',23.78800000,90.40800000,0xE61000000101000000273108AC1C9A56407D3F355EBAC93740,4.4,'safe','Walking area','Banani, Dhaka',NULL,'6AM-7PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(136,'Brac University Campus','education',23.75000000,90.37200000,0xE610000001010000002B8716D9CE9756400000000000C03740,4.8,'safe','University security','Mohakhali, Dhaka',NULL,'8AM-8PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(137,'NSU Campus','education',23.81700000,90.42500000,0xE6100000010100000033333333339B5640FED478E926D13740,4.7,'safe','North South University','Bashundhara, Dhaka',NULL,'8AM-10PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(138,'DBBL ATM Dhanmondi 27','other',23.74600000,90.38000000,0xE61000000101000000B81E85EB51985640E5D022DBF9BE3740,4.2,'safe','24/7 ATM, CCTV','Road 27, Dhanmondi',NULL,'24/7',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48'),
(139,'Bashundhara City ATM Zone','other',23.75100000,90.39100000,0xE610000001010000001B2FDD2406995640C74B378941C03740,4.6,'safe','Mall entrance area','Panthapath, Dhaka',NULL,'10AM-9PM',NULL,'2026-02-15 15:11:48','2026-02-15 15:11:48');
/*!40000 ALTER TABLE `leaf_nodes` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `legal_aid_providers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `legal_aid_providers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `organization_name` varchar(255) NOT NULL,
  `contact_person` varchar(100) DEFAULT NULL,
  `phone` varchar(20) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `district` varchar(100) DEFAULT NULL,
  `division` varchar(50) DEFAULT NULL,
  `specialization` text NOT NULL COMMENT 'Comma-separated: criminal,civil,family,labor,property,cyber,women_rights,human_rights',
  `language_support` text DEFAULT 'bn,en' COMMENT 'Comma-separated languages',
  `fee_structure` enum('free','low_cost','standard','pro_bono') DEFAULT 'free',
  `is_verified` tinyint(1) DEFAULT 0,
  `verified_by` int(11) DEFAULT NULL,
  `rating` decimal(3,2) DEFAULT 0.00,
  `review_count` int(11) DEFAULT 0,
  `cases_handled` int(11) DEFAULT 0,
  `success_rate` decimal(5,2) DEFAULT 0.00,
  `availability_hours` text DEFAULT NULL,
  `is_24_7` tinyint(1) DEFAULT 0,
  `status` enum('active','inactive','suspended') DEFAULT 'active',
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `city` (`city`,`district`),
  KEY `is_verified` (`is_verified`),
  KEY `status` (`status`),
  KEY `rating` (`rating`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `legal_aid_providers` WRITE;
/*!40000 ALTER TABLE `legal_aid_providers` DISABLE KEYS */;
INSERT INTO `legal_aid_providers` VALUES
(1,'Bangladesh Legal Aid and Services Trust (BLAST)',NULL,'01715220022','mail@blast.org.bd','1/1, Pioneer Road, Kakrail, Dhaka','Dhaka',NULL,NULL,'criminal,family,women_rights,human_rights','bn,en','free',1,NULL,0.00,0,0,0.00,NULL,0,'active','2026-02-15 20:18:27','2026-02-15 20:18:27'),
(2,'Ain o Salish Kendra (ASK)',NULL,'01711632510','ask@citechco.net','2/16, Block-B, Lalmatia, Dhaka','Dhaka',NULL,NULL,'women_rights,human_rights,labor','bn,en','pro_bono',1,NULL,0.00,0,0,0.00,NULL,0,'active','2026-02-15 20:18:27','2026-02-15 20:18:27'),
(3,'National Legal Aid Services Organization',NULL,'16430','nlaso@gmail.com','145, New Baily Road, Dhaka','Dhaka',NULL,NULL,'criminal,civil,family,property','bn,en','free',1,NULL,0.00,0,0,0.00,NULL,0,'active','2026-02-15 20:18:27','2026-02-15 20:18:27'),
(4,'Bangladesh National Woman Lawyers Association (BNWLA)',NULL,'01711223344','bnwla@bdonline.com','Road 27, House 603, Dhanmondi, Dhaka','Dhaka',NULL,NULL,'women_rights,cyber,family','bn,en','low_cost',1,NULL,0.00,0,0,0.00,NULL,0,'active','2026-02-15 20:18:27','2026-02-15 20:18:27');
/*!40000 ALTER TABLE `legal_aid_providers` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `legal_consultations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `legal_consultations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `report_id` int(11) DEFAULT NULL,
  `provider_id` int(11) NOT NULL,
  `consultation_type` enum('initial','follow_up','emergency','document_review') DEFAULT 'initial',
  `subject` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `preferred_date` date DEFAULT NULL,
  `preferred_time` time DEFAULT NULL,
  `status` enum('requested','scheduled','completed','cancelled','no_show') DEFAULT 'requested',
  `scheduled_at` datetime DEFAULT NULL,
  `completed_at` datetime DEFAULT NULL,
  `provider_notes` text DEFAULT NULL,
  `user_feedback` text DEFAULT NULL,
  `rating` int(1) DEFAULT NULL,
  `cost_bdt` decimal(10,2) DEFAULT 0.00,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `provider_id` (`provider_id`),
  KEY `report_id` (`report_id`),
  KEY `status` (`status`),
  CONSTRAINT `legal_consultations_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `legal_consultations_ibfk_2` FOREIGN KEY (`provider_id`) REFERENCES `legal_aid_providers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `legal_consultations_ibfk_3` FOREIGN KEY (`report_id`) REFERENCES `incident_reports` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `legal_consultations` WRITE;
/*!40000 ALTER TABLE `legal_consultations` DISABLE KEYS */;
/*!40000 ALTER TABLE `legal_consultations` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `legal_documents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `legal_documents` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `document_type` enum('form','template','guideline','law_reference','case_study') NOT NULL,
  `category` varchar(100) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `file_path` varchar(500) DEFAULT NULL,
  `file_url` varchar(500) DEFAULT NULL,
  `language` enum('bn','en','both') DEFAULT 'bn',
  `download_count` int(11) DEFAULT 0,
  `is_premium` tinyint(1) DEFAULT 0,
  `created_by` int(11) DEFAULT NULL,
  `status` enum('active','draft','archived') DEFAULT 'active',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `document_type` (`document_type`),
  KEY `status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `legal_documents` WRITE;
/*!40000 ALTER TABLE `legal_documents` DISABLE KEYS */;
INSERT INTO `legal_documents` VALUES
(1,'GD (General Diary) Sample Form','template','Police Matters','A standard template for filing a GD in any police station in Bangladesh.',NULL,NULL,'both',0,0,NULL,'active','2026-02-15 20:20:16'),
(2,'Nari o Shishu Nirjatan Case Guide','guideline','Women Rights','Steps to follow for filing a case under the Women and Children Repression Prevention Act.',NULL,NULL,'bn',0,0,NULL,'active','2026-02-15 20:20:16'),
(3,'Cyber Crime Complaint Process','guideline','Cyber Safety','Official guide to reporting online harassment to the Cyber Crime Investigation Division.',NULL,NULL,'bn',0,0,NULL,'active','2026-02-15 20:20:16'),
(4,'Digital Security Act Reference','law_reference','General Law','A simplified summary of important clauses for common citizens.',NULL,NULL,'en',0,0,NULL,'active','2026-02-15 20:20:16'),
(5,'Legal Aid Application Form','form','Legal Aid','Official form to apply for government legal aid services.',NULL,NULL,'bn',0,0,NULL,'active','2026-02-15 20:20:16');
/*!40000 ALTER TABLE `legal_documents` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `medical_support_providers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `medical_support_providers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `provider_name` varchar(255) NOT NULL,
  `provider_type` enum('hospital','clinic','counselor','psychologist','psychiatrist','trauma_center','ngo') NOT NULL,
  `specialization` text DEFAULT NULL,
  `phone` varchar(20) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  `address` text NOT NULL,
  `city` varchar(100) DEFAULT NULL,
  `district` varchar(100) DEFAULT NULL,
  `division` varchar(50) DEFAULT NULL,
  `is_24_7` tinyint(1) DEFAULT 0,
  `languages` text DEFAULT 'bn,en',
  `accepts_insurance` tinyint(1) DEFAULT 0,
  `insurance_types` text DEFAULT NULL,
  `fee_structure` enum('free','subsidized','standard','premium') DEFAULT 'free',
  `rating` decimal(3,2) DEFAULT 0.00,
  `review_count` int(11) DEFAULT 0,
  `is_verified` tinyint(1) DEFAULT 0,
  `verified_by` int(11) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `provider_type` (`provider_type`),
  KEY `district` (`district`),
  KEY `city` (`city`),
  KEY `is_verified` (`is_verified`),
  KEY `status` (`status`),
  KEY `rating` (`rating`),
  KEY `fee_structure` (`fee_structure`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `medical_support_providers` WRITE;
/*!40000 ALTER TABLE `medical_support_providers` DISABLE KEYS */;
INSERT INTO `medical_support_providers` VALUES
(1,'Dhaka Medical College Hospital','hospital','Emergency, Trauma, Surgery','01711223344',NULL,NULL,'Ramna, Dhaka','Dhaka',NULL,NULL,1,'bn,en',0,NULL,'free',0.00,0,1,NULL,'active','2026-02-15 20:18:41','2026-02-15 20:18:41'),
(2,'United Hospital Limited','hospital','Emergency, Cardiac, ICU','10666',NULL,NULL,'Plot 15, Road 71, Gulshan 2, Dhaka','Dhaka',NULL,NULL,1,'bn,en',0,NULL,'premium',0.00,0,1,NULL,'active','2026-02-15 20:18:41','2026-02-15 20:18:41'),
(3,'Apollo/Evercare Hospital','hospital','Trauma, Neurology, Emergency','01713041234',NULL,NULL,'Plot 81, Block E, Bashundhara R/A, Dhaka','Dhaka',NULL,NULL,1,'bn,en',0,NULL,'premium',0.00,0,1,NULL,'active','2026-02-15 20:18:41','2026-02-15 20:18:41'),
(4,'Moner Bondhu (Mental Health)','ngo','Counseling, Trauma Support, Mental Health','01776632344',NULL,NULL,'Banani, Dhaka','Dhaka',NULL,NULL,0,'bn,en',0,NULL,'subsidized',0.00,0,1,NULL,'active','2026-02-15 20:18:41','2026-02-15 20:18:41'),
(5,'National Institute of Traumatology (NITOR)','hospital','Orthopedic, Trauma','02-9112150',NULL,NULL,'Sher-e-Bangla Nagar, Dhaka','Dhaka',NULL,NULL,1,'bn,en',0,NULL,'free',0.00,0,1,NULL,'active','2026-02-15 20:18:41','2026-02-15 20:18:41');
/*!40000 ALTER TABLE `medical_support_providers` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `neighborhood_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `neighborhood_groups` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `area_name` varchar(100) NOT NULL,
  `ward_number` varchar(20) DEFAULT NULL,
  `union_name` varchar(100) DEFAULT NULL,
  `division_id` int(11) NOT NULL,
  `district_id` int(11) NOT NULL,
  `upazila_id` int(11) DEFAULT NULL,
  `created_by` int(11) NOT NULL,
  `member_count` int(11) DEFAULT 0,
  `active_members` int(11) DEFAULT 0,
  `is_verified` tinyint(1) DEFAULT 0,
  `verified_by` int(11) DEFAULT NULL,
  `status` enum('active','inactive','suspended','pending_approval') DEFAULT 'pending_approval',
  `privacy_level` enum('public','private','invite_only') DEFAULT 'public',
  `rules` text DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_neighborhood_location` (`division_id`,`district_id`,`upazila_id`),
  KEY `created_by` (`created_by`),
  KEY `status` (`status`),
  KEY `is_verified` (`is_verified`),
  KEY `neighborhood_groups_ibfk_3` (`district_id`),
  KEY `neighborhood_groups_ibfk_4` (`upazila_id`),
  CONSTRAINT `neighborhood_groups_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `neighborhood_groups_ibfk_2` FOREIGN KEY (`division_id`) REFERENCES `divisions` (`id`),
  CONSTRAINT `neighborhood_groups_ibfk_3` FOREIGN KEY (`district_id`) REFERENCES `districts` (`id`),
  CONSTRAINT `neighborhood_groups_ibfk_4` FOREIGN KEY (`upazila_id`) REFERENCES `upazilas` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `neighborhood_groups` WRITE;
/*!40000 ALTER TABLE `neighborhood_groups` DISABLE KEYS */;
/*!40000 ALTER TABLE `neighborhood_groups` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `type` enum('alert','report_update','dispute_update','system','emergency') DEFAULT 'system',
  `action_url` varchar(255) DEFAULT NULL,
  `action_data` text DEFAULT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `is_sent` tinyint(1) DEFAULT 0,
  `email_sent` tinyint(1) DEFAULT 0,
  `sms_sent` tinyint(1) DEFAULT 0,
  `push_sent` tinyint(1) DEFAULT 0,
  `created_at` datetime DEFAULT current_timestamp(),
  `read_at` datetime DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `type` (`type`),
  KEY `is_read` (`is_read`),
  KEY `created_at` (`created_at`),
  KEY `expires_at` (`expires_at`),
  KEY `idx_notif_user_read` (`user_id`,`is_read`),
  KEY `idx_notif_user_created` (`user_id`,`created_at`),
  KEY `idx_notif_type` (`type`),
  CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=238 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `panic_alerts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `panic_alerts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `trigger_method` enum('app_button','sms_keyword','voice_command','automated') NOT NULL,
  `location_name` varchar(255) DEFAULT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `message` text DEFAULT NULL,
  `emergency_contacts_notified` int(11) DEFAULT 0,
  `police_notified` tinyint(1) DEFAULT 0,
  `ambulance_notified` tinyint(1) DEFAULT 0,
  `fire_service_notified` tinyint(1) DEFAULT 0,
  `status` enum('active','acknowledged','false_alarm','resolved') DEFAULT 'active',
  `response_time_seconds` int(11) DEFAULT NULL,
  `triggered_at` datetime DEFAULT current_timestamp(),
  `resolved_at` datetime DEFAULT NULL,
  `responders_count` int(11) DEFAULT 0 COMMENT 'Number of people responding',
  `community_notified` tinyint(1) DEFAULT 0 COMMENT 'Whether nearby users were notified',
  `broadcast_radius` int(11) DEFAULT 5000 COMMENT 'Radius in meters for community broadcast',
  `nearby_users_count` int(11) DEFAULT 0 COMMENT 'Number of nearby users at time of alert',
  `community_alert_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `status` (`status`),
  KEY `triggered_at` (`triggered_at`),
  KEY `idx_panic_status` (`status`),
  KEY `idx_panic_user` (`user_id`,`triggered_at`),
  KEY `idx_panic_geo` (`latitude`,`longitude`),
  CONSTRAINT `panic_alerts_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `panic_alerts` WRITE;
/*!40000 ALTER TABLE `panic_alerts` DISABLE KEYS */;
/*!40000 ALTER TABLE `panic_alerts` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `panic_notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `panic_notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `panic_alert_id` int(11) NOT NULL,
  `contact_id` int(11) DEFAULT NULL,
  `notification_type` enum('sms','whatsapp','email','call','push') NOT NULL,
  `recipient` varchar(255) NOT NULL,
  `message` text DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `status` enum('pending','sent','delivered','failed') DEFAULT 'pending',
  `sent_at` datetime DEFAULT NULL,
  `delivered_at` datetime DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `panic_alert_id` (`panic_alert_id`),
  KEY `contact_id` (`contact_id`),
  KEY `status` (`status`),
  KEY `created_at` (`created_at`),
  CONSTRAINT `panic_notifications_ibfk_1` FOREIGN KEY (`panic_alert_id`) REFERENCES `panic_alerts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `panic_notifications_ibfk_2` FOREIGN KEY (`contact_id`) REFERENCES `emergency_contacts` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `panic_notifications` WRITE;
/*!40000 ALTER TABLE `panic_notifications` DISABLE KEYS */;
/*!40000 ALTER TABLE `panic_notifications` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `safe_spaces`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `safe_spaces` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `category` enum('community_center','police_station','hospital','school','library','business','religious','other') NOT NULL,
  `address` text NOT NULL,
  `latitude` decimal(10,8) NOT NULL,
  `longitude` decimal(11,8) NOT NULL,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT 'Bangladesh',
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  `hours_of_operation` text DEFAULT NULL,
  `is_verified` tinyint(1) DEFAULT 0,
  `verified_by` int(11) DEFAULT NULL,
  `verified_date` datetime DEFAULT NULL,
  `status` enum('active','inactive','pending_verification') DEFAULT 'pending_verification',
  `average_rating` decimal(3,2) DEFAULT 0.00,
  `review_count` int(11) DEFAULT 0,
  `features` text DEFAULT NULL,
  `accessibility_features` text DEFAULT NULL,
  `created_by` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `verified_by` (`verified_by`),
  KEY `created_by` (`created_by`),
  KEY `category` (`category`),
  KEY `is_verified` (`is_verified`),
  KEY `status` (`status`),
  KEY `latitude` (`latitude`,`longitude`),
  KEY `city` (`city`,`state`),
  KEY `average_rating` (`average_rating`),
  CONSTRAINT `safe_spaces_ibfk_1` FOREIGN KEY (`verified_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `safe_spaces_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=213 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `safe_spaces` WRITE;
/*!40000 ALTER TABLE `safe_spaces` DISABLE KEYS */;
INSERT INTO `safe_spaces` VALUES
(1,'Dhanmondi 32 Police Box','Well-lit police assistance point with 24/7 presence.','police_station','Road 32, Dhanmondi, Dhaka',23.75160000,90.37750000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,NULL,1,NULL,NULL,'active',0.00,0,'CCTV, 24/7 Guards, Help Desk',NULL,NULL,'2026-02-15 20:25:52','2026-02-15 20:25:52'),
(2,'Bashundhara City Security Hub','Central security desk and safe waiting area inside the mall.','business','Panthapath, Dhaka',23.75110000,90.39080000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,NULL,1,NULL,NULL,'active',0.00,0,'CCTV, First Aid, Lost and Found',NULL,NULL,'2026-02-15 20:25:52','2026-02-15 20:25:52'),
(3,'Gulshan 2 Metro Shelter','Designated safe zone near the metro rail pillar for emergency refuge.','other','Gulshan Circle 2, Dhaka',23.79250000,90.41620000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,NULL,1,NULL,NULL,'active',0.00,0,'Emergency Button, Well Lit',NULL,NULL,'2026-02-15 20:25:52','2026-02-15 20:25:52'),
(4,'United International University (UIU)','Educational campus with restricted entry and active security monitoring.','school','Madani Avenue, Badda, Dhaka',23.79770000,90.44970000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,NULL,1,NULL,NULL,'active',0.00,0,'CCTV, Security Gates, 24/7 Security',NULL,NULL,'2026-02-15 20:25:52','2026-02-15 20:25:52'),
(5,'Mirpur 10 Community Center','Spacious public building often used for community safety meetings.','community_center','Mirpur 10, Dhaka',23.80690000,90.36870000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,NULL,1,NULL,NULL,'active',0.00,0,'Public Phone, Guarded Entrance',NULL,NULL,'2026-02-15 20:25:52','2026-02-15 20:25:52'),
(6,'Shyamoli Police Box','24/7 police assistance near Shyamoli Square','police_station','Shyamoli Square, Dhaka',23.77520000,90.36850000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'CCTV, Help Desk',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(7,'Kamalapur Railway Women Help Desk','Women help desk, safe waiting area','other','Kamalapur Station, Dhaka',23.72980000,90.42720000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'CCTV, Women Cell',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(8,'Rampura Security Post','Security post near Rampura Bridge','business','Rampura, Dhaka',23.76250000,90.42480000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'8AM-10PM',1,NULL,NULL,'active',0.00,0,'CCTV, Guard',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(9,'Khilgaon Thana','Police station with women desk','police_station','Khilgaon, Dhaka',23.75220000,90.43350000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'Women Cell, CCTV',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(10,'Paltan Metro Gate A','Safe zone near metro, well lit','other','Paltan, Dhaka',23.73150000,90.41250000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'6AM-10PM',1,NULL,NULL,'active',0.00,0,'Emergency Button, CCTV',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(11,'Pallabi Police Box','Police assistance Pallabi area','police_station','Pallabi, Mirpur, Dhaka',23.81250000,90.35820000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'CCTV, Help Desk',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(12,'Jatrabari Thana','Police station with women support','police_station','Jatrabari, Dhaka',23.71850000,90.43480000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'Women Cell, 24/7',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(13,'Gabtoli Bus Terminal Security','Security desk at bus terminal','business','Gabtoli, Dhaka',23.76820000,90.35480000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'5AM-11PM',1,NULL,NULL,'active',0.00,0,'CCTV, Lost & Found',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(14,'Agargaon Taltola Metro','Safe zone near metro station','other','Agargaon, Dhaka',23.77750000,90.37520000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'6AM-10PM',1,NULL,NULL,'active',0.00,0,'Well Lit, CCTV',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(15,'Demra Thana','Police station Demra area','police_station','Demra, Dhaka',23.71020000,90.44450000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'Women Desk, CCTV',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(16,'Motijheel CA Police Box','Police assistance commercial area','police_station','Motijheel C/A, Dhaka',23.72520000,90.41850000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'CCTV, Help Desk',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(17,'Kalshi Metro Shelter','Designated safe zone near metro','other','Kalshi, Dhaka',23.82520000,90.37180000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'6AM-10PM',1,NULL,NULL,'active',0.00,0,'Emergency Button, Well Lit',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(18,'Square Hospital ER','Hospital emergency - safe refuge','other','Panthapath, Dhaka',23.75080000,90.39120000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'24/7, Security',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(19,'Kawran Bazar Police Box','Police post near Karwan Bazar','police_station','Kawran Bazar, Dhaka',23.75150000,90.38420000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'CCTV, Help Desk',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(20,'Bashundhara R/A Gate','Safe zone residential area entrance','business','Bashundhara R/A, Dhaka',23.81780000,90.42150000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'Security, CCTV',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(21,'Adabor Community Center','Community safe space','community_center','Adabor, Dhaka',23.74720000,90.36480000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'8AM-8PM',1,NULL,NULL,'active',0.00,0,'Public Phone, Guard',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(22,'Nilkhet DU Gate','University area safe zone','school','Nilkhet, Dhaka',23.73250000,90.39820000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'8AM-10PM',1,NULL,NULL,'active',0.00,0,'Crowded, Safe',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(23,'Azimpur Thana','Police station Azimpur','police_station','Azimpur, Dhaka',23.72620000,90.40420000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'Women Cell, CCTV',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(24,'Malibagh Police Box','Police assistance Malibagh','police_station','Malibagh, Dhaka',23.75820000,90.42950000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'CCTV, Help Desk',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(25,'Kuratoli Police Outpost','Police post Kuratoli area','police_station','Kuratoli, Dhaka',23.82020000,90.42780000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'CCTV, Security',NULL,NULL,'2026-02-15 21:45:22','2026-12-26 20:31:51'),
(206,'Uttara North Metro Gate','Safe waiting area near metro, security present','other','Uttara Sector 15 Metro, Dhaka',23.87000000,90.39800000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'6AM-10PM',1,NULL,NULL,'active',0.00,0,'CCTV, Security Guard',NULL,NULL,'2026-02-15 21:11:48','2026-12-26 20:31:51'),
(207,'Farmgate Metro Station Entrance','Designated safe zone, well lit','other','Farmgate MRT Station, Dhaka',23.75450000,90.38750000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'6AM-10PM',1,NULL,NULL,'active',0.00,0,'Emergency Button, Well Lit',NULL,NULL,'2026-02-15 21:11:48','2026-12-26 20:31:51'),
(208,'Gulshan 1 Police Box','24/7 police assistance','police_station','Gulshan 1 Circle, Dhaka',23.78000000,90.41200000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'CCTV, Help Desk',NULL,NULL,'2026-02-15 21:11:48','2026-12-26 20:31:51'),
(209,'Badda Thana','Police station - women desk available','police_station','Badda, Dhaka',23.78500000,90.44200000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'Women Cell, CCTV',NULL,NULL,'2026-02-15 21:11:48','2026-12-26 20:31:51'),
(210,'DU TSC Cafe Area','University area, student presence','','Dhaka University, Dhaka',23.73350000,90.39680000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'8AM-10PM',1,NULL,NULL,'active',0.00,0,'Crowded, Safe',NULL,NULL,'2026-02-15 21:11:48','2026-12-26 20:31:51'),
(211,'BRAC University Gate','Campus security, safe entrance','school','Mohakhali, Dhaka',23.75000000,90.37200000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'8AM-8PM',1,NULL,NULL,'active',0.00,0,'Security, CCTV',NULL,NULL,'2026-02-15 21:11:48','2026-12-26 20:31:51'),
(212,'Mohammadpur Thana','Police station with women support','police_station','Mohammadpur, Dhaka',23.76200000,90.36500000,'Dhaka',NULL,'Bangladesh',NULL,NULL,NULL,'24/7',1,NULL,NULL,'active',0.00,0,'Women Desk, 24/7',NULL,NULL,'2026-02-15 21:11:48','2026-12-26 20:31:51');
/*!40000 ALTER TABLE `safe_spaces` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `safe_zones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `safe_zones` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `boundary` polygon NOT NULL,
  `safety_level` enum('high','medium','low') NOT NULL DEFAULT 'medium',
  `created_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  SPATIAL KEY `idx_boundary` (`boundary`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `safe_zones_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `safe_zones` WRITE;
/*!40000 ALTER TABLE `safe_zones` DISABLE KEYS */;
INSERT INTO `safe_zones` VALUES
(1,'Dhanmondi Lake Perimeter','Well-monitored lake area with walking path',0xE6100000010300000001000000050000001D5A643BDF9756405839B4C876BE37408D976E12839856405839B4C876BE37408D976E12839856408D976E1283C037401D5A643BDF9756408D976E1283C037401D5A643BDF9756405839B4C876BE3740,'high',NULL,'2026-02-15 15:11:48','2026-12-26 20:31:51'),
(2,'Gulshan 2 Commercial','Gulshan 2 main commercial zone',0xE610000001030000000100000005000000273108AC1C9A56407D3F355EBAC937405EBA490C029B56407D3F355EBAC937405EBA490C029B56403F355EBA49CC3740273108AC1C9A56403F355EBA49CC3740273108AC1C9A56407D3F355EBAC93740,'high',NULL,'2026-02-15 15:11:48','2026-12-26 20:31:51'),
(3,'Uttara Sector 3 Residential','Residential sector with community watch',0xE6100000010300000001000000050000000C022B8716995640CFF753E3A5DB37407D3F355EBA995640CFF753E3A5DB37407D3F355EBA99564091ED7C3F35DE37400C022B871699564091ED7C3F35DE37400C022B8716995640CFF753E3A5DB3740,'high',NULL,'2026-02-15 15:11:48','2026-12-26 20:31:51'),
(4,'UIU Campus Area','University campus and surrounding',0xE61000000103000000010000000500000023DBF97E6A9C5640986E1283C0CA374077BE9F1A2F9D5640986E1283C0CA374077BE9F1A2F9D56405A643BDF4FCD374023DBF97E6A9C56405A643BDF4FCD374023DBF97E6A9C5640986E1283C0CA3740,'high',NULL,'2026-02-15 15:11:48','2026-12-26 20:31:51');
/*!40000 ALTER TABLE `safe_zones` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `safety_courses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `safety_courses` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `course_title` varchar(255) NOT NULL,
  `course_description` text DEFAULT NULL,
  `category` enum('self_defense','cyber_safety','legal_rights','emergency_response','prevention','awareness') NOT NULL,
  `target_audience` text DEFAULT 'general',
  `duration_minutes` int(11) DEFAULT NULL,
  `content_type` enum('video','interactive','text','quiz','mixed') DEFAULT 'mixed',
  `content_url` varchar(500) DEFAULT NULL,
  `thumbnail_url` varchar(500) DEFAULT NULL,
  `is_premium` tinyint(1) DEFAULT 0,
  `instructor_name` varchar(100) DEFAULT NULL,
  `language` enum('bn','en','both') DEFAULT 'bn',
  `enrollment_count` int(11) DEFAULT 0,
  `completion_count` int(11) DEFAULT 0,
  `average_rating` decimal(3,2) DEFAULT 0.00,
  `rating_count` int(11) DEFAULT 0,
  `status` enum('active','draft','archived') DEFAULT 'active',
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `category` (`category`),
  KEY `status` (`status`),
  KEY `language` (`language`),
  KEY `is_premium` (`is_premium`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `safety_courses` WRITE;
/*!40000 ALTER TABLE `safety_courses` DISABLE KEYS */;
INSERT INTO `safety_courses` VALUES
(1,'Basic Self-Defense for Women','Learn essential physical techniques to protect yourself in emergencies.','self_defense','general',NULL,'mixed',NULL,NULL,0,'Farzana Ahmed','both',10,8,0.00,0,'active','2026-02-15 20:17:56','2026-02-15 21:11:47'),
(2,'Cyber Security Awareness','How to stay safe from online harassment and scams in Bangladesh.','cyber_safety','general',NULL,'mixed',NULL,NULL,0,'Tanvir Rahman','bn',8,5,0.00,0,'active','2026-02-15 20:17:56','2026-02-15 21:11:48'),
(3,'Emergency First Aid 101','Primary medical response steps before reaching a hospital.','emergency_response','general',NULL,'mixed',NULL,NULL,0,'Dr. Sajid Hossain','bn',8,6,0.00,0,'active','2026-02-15 20:17:56','2026-02-15 21:11:48'),
(4,'Understanding Your Legal Rights','A guide to Bangladeshi laws regarding harassment and assault.','legal_rights','general',NULL,'mixed',NULL,NULL,0,'Advocate Sumaiya','bn',6,2,0.00,0,'active','2026-02-15 20:17:56','2026-02-15 21:11:48');
/*!40000 ALTER TABLE `safety_courses` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `safety_resources`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `safety_resources` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `category` enum('helpline','guide','emergency','support_group','legal','medical','counseling') NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `is_24_7` tinyint(1) DEFAULT 0,
  `hours_of_operation` text DEFAULT NULL,
  `languages` text DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT 'Bangladesh',
  `is_national` tinyint(1) DEFAULT 0,
  `is_verified` tinyint(1) DEFAULT 0,
  `verified_by` int(11) DEFAULT NULL,
  `status` enum('active','inactive','pending') DEFAULT 'active',
  `views_count` int(11) DEFAULT 0,
  `contact_count` int(11) DEFAULT 0,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `verified_by` (`verified_by`),
  KEY `category` (`category`),
  KEY `is_verified` (`is_verified`),
  KEY `status` (`status`),
  KEY `city` (`city`,`state`),
  KEY `is_24_7` (`is_24_7`),
  FULLTEXT KEY `ft_resource_search` (`title`,`description`),
  CONSTRAINT `safety_resources_ibfk_1` FOREIGN KEY (`verified_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `safety_resources` WRITE;
/*!40000 ALTER TABLE `safety_resources` DISABLE KEYS */;
INSERT INTO `safety_resources` VALUES
(1,'BRAC Human Rights & Legal Aid','Provides legal and social protection for the marginalized.','legal','02-9881265',NULL,'www.brac.net',NULL,0,NULL,NULL,NULL,NULL,'Bangladesh',1,0,NULL,'active',0,0,'2026-02-15 20:20:23','2026-02-15 20:20:23'),
(2,'Sajida Foundation Counseling','Professional mental health and trauma support services.','counseling','01777771515',NULL,'www.sajidafoundation.org',NULL,1,NULL,NULL,NULL,NULL,'Bangladesh',1,0,NULL,'active',0,0,'2026-02-15 20:20:23','2026-02-15 20:20:23'),
(3,'Bangladesh Mohila Parishad','A leading organization for womens rights and support groups.','support_group','02-9110817',NULL,'www.mahilaparishad.org',NULL,0,NULL,NULL,NULL,NULL,'Bangladesh',1,0,NULL,'active',0,0,'2026-02-15 20:20:23','2026-02-15 20:20:23'),
(4,'Maya (Digital Health & Safety)','An anonymous platform for legal and medical advice.','helpline','01711223344',NULL,'www.maya.com.bd',NULL,1,NULL,NULL,NULL,NULL,'Bangladesh',1,0,NULL,'active',0,0,'2026-02-15 20:20:23','2026-02-15 20:20:23');
/*!40000 ALTER TABLE `safety_resources` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `support_referrals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `support_referrals` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `report_id` int(11) DEFAULT NULL,
  `provider_id` int(11) NOT NULL,
  `referral_type` enum('medical','counseling','emergency','follow_up') NOT NULL,
  `priority` enum('low','medium','high','urgent') DEFAULT 'medium',
  `reason` text DEFAULT NULL,
  `status` enum('pending','contacted','appointment_scheduled','completed','declined') DEFAULT 'pending',
  `referred_at` datetime DEFAULT current_timestamp(),
  `appointment_date` datetime DEFAULT NULL,
  `completed_at` datetime DEFAULT NULL,
  `user_feedback` text DEFAULT NULL,
  `rating` int(1) DEFAULT NULL,
  `provider_notes` text DEFAULT NULL,
  `is_anonymous` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `provider_id` (`provider_id`),
  KEY `report_id` (`report_id`),
  KEY `status` (`status`),
  KEY `referral_type` (`referral_type`),
  KEY `priority` (`priority`),
  CONSTRAINT `support_referrals_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `support_referrals_ibfk_2` FOREIGN KEY (`provider_id`) REFERENCES `medical_support_providers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `support_referrals` WRITE;
/*!40000 ALTER TABLE `support_referrals` DISABLE KEYS */;
/*!40000 ALTER TABLE `support_referrals` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `system_statistics`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `system_statistics` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `date` date NOT NULL,
  `new_users` int(11) DEFAULT 0,
  `active_users` int(11) DEFAULT 0,
  `total_users` int(11) DEFAULT 0,
  `new_reports` int(11) DEFAULT 0,
  `resolved_reports` int(11) DEFAULT 0,
  `total_reports` int(11) DEFAULT 0,
  `new_alerts` int(11) DEFAULT 0,
  `active_alerts` int(11) DEFAULT 0,
  `total_alerts` int(11) DEFAULT 0,
  `avg_response_time_minutes` decimal(8,2) DEFAULT 0.00,
  `min_response_time_minutes` int(11) DEFAULT 0,
  `max_response_time_minutes` int(11) DEFAULT 0,
  `top_cities` text DEFAULT NULL,
  `top_categories` text DEFAULT NULL,
  `system_uptime_percentage` decimal(5,2) DEFAULT 100.00,
  `avg_page_load_time` decimal(5,2) DEFAULT 0.00,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `date` (`date`),
  KEY `date_2` (`date`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `system_statistics` WRITE;
/*!40000 ALTER TABLE `system_statistics` DISABLE KEYS */;
/*!40000 ALTER TABLE `system_statistics` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `upazilas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `upazilas` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `district_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `upazilas_name_unique` (`district_id`,`name`),
  KEY `upazilas_district_idx` (`district_id`),
  CONSTRAINT `upazilas_ibfk_1` FOREIGN KEY (`district_id`) REFERENCES `districts` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `upazilas` WRITE;
/*!40000 ALTER TABLE `upazilas` DISABLE KEYS */;
INSERT INTO `upazilas` VALUES
(1,1,'Dhanmondi','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(2,1,'Mirpur','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(3,1,'Uttara','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(4,1,'Gulshan','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(5,1,'Banani','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(6,1,'Mohammadpur','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(7,1,'Badda','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(8,1,'Farmgate','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(9,1,'Khilgaon','2026-02-15 20:01:29','2026-02-15 20:01:29'),
(10,1,'Paltan','2026-02-15 20:01:29','2026-02-15 20:01:29');
/*!40000 ALTER TABLE `upazilas` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `user_alert_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_alert_settings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `allow_community_alerts` tinyint(1) DEFAULT 1,
  `alert_radius` int(11) DEFAULT 5000 COMMENT 'Radius in meters',
  `notify_push` tinyint(1) DEFAULT 1,
  `notify_sound` tinyint(1) DEFAULT 1,
  `notify_email` tinyint(1) DEFAULT 0,
  `notify_sms` tinyint(1) DEFAULT 0,
  `quiet_hours_start` time DEFAULT NULL,
  `quiet_hours_end` time DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_allow_alerts` (`allow_community_alerts`),
  CONSTRAINT `user_alert_settings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `user_alert_settings` WRITE;
/*!40000 ALTER TABLE `user_alert_settings` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_alert_settings` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `user_area_ratings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_area_ratings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `area_id` int(11) NOT NULL,
  `safety_rating` int(1) NOT NULL,
  `comments` text DEFAULT NULL,
  `factors` text DEFAULT NULL,
  `is_verified_resident` tinyint(1) DEFAULT 0,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_area` (`user_id`,`area_id`),
  KEY `user_id` (`user_id`),
  KEY `area_id` (`area_id`),
  KEY `safety_rating` (`safety_rating`),
  CONSTRAINT `user_area_ratings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_area_ratings_ibfk_2` FOREIGN KEY (`area_id`) REFERENCES `area_safety_scores` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `user_area_ratings` WRITE;
/*!40000 ALTER TABLE `user_area_ratings` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_area_ratings` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_after_area_rating_insert` AFTER INSERT ON `user_area_ratings` FOR EACH ROW BEGIN
  UPDATE `area_safety_scores`
  SET
    `user_ratings_score` = (
      SELECT ROUND(AVG(uar.safety_rating) * 2, 2)
      FROM `user_area_ratings` uar
      WHERE uar.area_id = NEW.area_id
    ),
    `last_updated` = NOW()
  WHERE `id` = NEW.area_id;
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_after_area_rating_update` AFTER UPDATE ON `user_area_ratings` FOR EACH ROW BEGIN
  UPDATE `area_safety_scores`
  SET
    `user_ratings_score` = (
      SELECT ROUND(AVG(uar.safety_rating) * 2, 2)
      FROM `user_area_ratings` uar
      WHERE uar.area_id = NEW.area_id
    ),
    `last_updated` = NOW()
  WHERE `id` = NEW.area_id;
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `user_preferences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_preferences` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `email_notifications` tinyint(1) DEFAULT 1,
  `sms_notifications` tinyint(1) DEFAULT 0,
  `push_notifications` tinyint(1) DEFAULT 1,
  `alert_radius_km` decimal(5,2) DEFAULT 1.00,
  `alert_types` text DEFAULT NULL,
  `profile_visibility` enum('public','private','friends_only') DEFAULT 'private',
  `location_sharing` tinyint(1) DEFAULT 0,
  `anonymous_reporting` tinyint(1) DEFAULT 1,
  `preferred_language` enum('en','bn') DEFAULT 'en',
  `timezone` varchar(50) DEFAULT 'Asia/Dhaka',
  `emergency_contacts` text DEFAULT NULL,
  `theme_preference` enum('light','dark','auto') DEFAULT 'auto',
  `accessibility_features` text DEFAULT NULL,
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  KEY `user_id_2` (`user_id`),
  CONSTRAINT `user_preferences_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `user_preferences` WRITE;
/*!40000 ALTER TABLE `user_preferences` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_preferences` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `user_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_sessions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `session_token` varchar(255) NOT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `device_type` enum('desktop','mobile','tablet') DEFAULT 'desktop',
  `login_time` datetime DEFAULT current_timestamp(),
  `last_activity` datetime DEFAULT current_timestamp(),
  `is_active` tinyint(1) DEFAULT 1,
  `logout_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `idx_session_user` (`user_id`),
  KEY `idx_session_active` (`is_active`,`last_activity`),
  CONSTRAINT `user_sessions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `user_sessions` WRITE;
/*!40000 ALTER TABLE `user_sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_sessions` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) DEFAULT NULL,
  `email` varchar(100) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `bio` text DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `display_name` varchar(100) DEFAULT NULL,
  `firebase_uid` varchar(128) DEFAULT NULL,
  `provider` varchar(32) DEFAULT 'local',
  `email_verified` tinyint(1) DEFAULT 0,
  `is_admin` tinyint(1) DEFAULT 0,
  `verification_token` varchar(255) DEFAULT NULL,
  `password_reset_token` varchar(255) DEFAULT NULL,
  `reset_token_expires` datetime DEFAULT NULL,
  `status` varchar(16) DEFAULT 'active',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` datetime DEFAULT current_timestamp(),
  `last_login` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `nid_number` varchar(20) DEFAULT NULL,
  `nid_front_photo` varchar(255) DEFAULT NULL,
  `nid_back_photo` varchar(255) DEFAULT NULL,
  `face_verified` tinyint(1) DEFAULT 0,
  `nid_verified` tinyint(1) DEFAULT 0,
  `verification_status` enum('pending','under_review','verified','rejected') DEFAULT 'pending',
  `current_latitude` decimal(10,8) DEFAULT NULL COMMENT 'Current GPS latitude',
  `current_longitude` decimal(11,8) DEFAULT NULL COMMENT 'Current GPS longitude',
  `last_location_update` timestamp NULL DEFAULT NULL COMMENT 'Last time location was updated',
  `is_online` tinyint(1) DEFAULT 0 COMMENT 'Whether user is currently active',
  `last_seen` timestamp NULL DEFAULT NULL COMMENT 'Last activity timestamp',
  `profile_picture` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `idx_users_email` (`email`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `nid_number` (`nid_number`),
  KEY `firebase_uid` (`firebase_uid`),
  KEY `verification_token` (`verification_token`),
  KEY `password_reset_token` (`password_reset_token`),
  KEY `verification_status` (`verification_status`),
  KEY `status` (`status`),
  KEY `is_active` (`is_active`),
  KEY `idx_is_admin` (`is_admin`),
  KEY `idx_is_online` (`is_online`),
  KEY `idx_last_seen` (`last_seen`),
  KEY `idx_users_online_geo` (`is_online`,`current_latitude`,`current_longitude`),
  KEY `idx_users_admin` (`is_admin`),
  KEY `idx_users_active` (`is_active`,`created_at`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `tr_users_after_insert_audit` AFTER INSERT ON `users` FOR EACH ROW BEGIN
  INSERT INTO `audit_logs` (`user_id`, `action`, `table_name`, `record_id`, `old_values`, `new_values`, `created_at`)
  VALUES (NEW.id, 'INSERT', 'users', NEW.id, NULL,
          JSON_OBJECT('email', NEW.email, 'status', NEW.status, 'is_active', NEW.is_active),
          NOW());
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `tr_users_after_update_audit` AFTER UPDATE ON `users` FOR EACH ROW BEGIN
  INSERT INTO `audit_logs` (`user_id`, `action`, `table_name`, `record_id`, `old_values`, `new_values`, `created_at`)
  VALUES (NEW.id, 'UPDATE', 'users', NEW.id,
          JSON_OBJECT('email', OLD.email, 'status', OLD.status, 'is_active', OLD.is_active),
          JSON_OBJECT('email', NEW.email, 'status', NEW.status, 'is_active', NEW.is_active),
          NOW());
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER `tr_users_after_delete_audit` AFTER DELETE ON users FOR EACH ROW INSERT INTO audit_logs (user_id, action, table_name, record_id, old_values, created_at)
        VALUES (NULL, 'DELETE', 'users', OLD.id, JSON_OBJECT('status', OLD.status, 'is_active', OLD.is_active), NOW()) 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `v_incident_zones_summary`;
/*!50001 DROP VIEW IF EXISTS `v_incident_zones_summary`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `v_incident_zones_summary` AS SELECT
 NULL AS `id`,
 NULL AS `zone_name`,
 NULL AS `area_name`,
 NULL AS `latitude`,
 NULL AS `longitude`,
 NULL AS `report_count`,
 NULL AS `zone_status`,
 NULL AS `last_incident_date`,
 NULL AS `first_incident_date`,
 NULL AS `total_reports`,
 NULL AS `critical_count`,
 NULL AS `high_count`,
 NULL AS `resolved_count` */;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `vw_active_incidents_with_user`;
/*!50001 DROP VIEW IF EXISTS `vw_active_incidents_with_user`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_active_incidents_with_user` AS SELECT
 NULL AS `id`,
 NULL AS `title`,
 NULL AS `category`,
 NULL AS `severity`,
 NULL AS `status`,
 NULL AS `latitude`,
 NULL AS `longitude`,
 NULL AS `location_name`,
 NULL AS `reported_date`,
 NULL AS `reporter_name`,
 NULL AS `reporter_email`,
 NULL AS `assigned_to_name` */;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `vw_area_danger_rankings`;
/*!50001 DROP VIEW IF EXISTS `vw_area_danger_rankings`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_area_danger_rankings` AS SELECT
 NULL AS `id`,
 NULL AS `area_name`,
 NULL AS `safety_score`,
 NULL AS `total_incidents`,
 NULL AS `danger_level`,
 NULL AS `safety_rank` */;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `vw_monthly_incident_trend`;
/*!50001 DROP VIEW IF EXISTS `vw_monthly_incident_trend`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_monthly_incident_trend` AS SELECT
 NULL AS `report_year`,
 NULL AS `report_month`,
 NULL AS `category`,
 NULL AS `incident_count` */;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `vw_user_safety_summary`;
/*!50001 DROP VIEW IF EXISTS `vw_user_safety_summary`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_user_safety_summary` AS SELECT
 NULL AS `user_id`,
 NULL AS `display_name`,
 NULL AS `email`,
 NULL AS `is_admin`,
 NULL AS `member_since`,
 NULL AS `total_reports`,
 NULL AS `resolved`,
 NULL AS `safety_engagement_score`,
 NULL AS `community_rank`,
 NULL AS `percentile` */;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `walk_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `walk_sessions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `session_token` varchar(64) NOT NULL,
  `start_time` datetime DEFAULT current_timestamp(),
  `end_time` datetime DEFAULT NULL,
  `status` enum('active','completed','emergency') DEFAULT 'active',
  `destination` varchar(255) DEFAULT NULL,
  `estimated_duration_minutes` int(11) DEFAULT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `location_at` datetime DEFAULT NULL,
  `expected_end` datetime DEFAULT NULL,
  `panic_alert_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `session_token` (`session_token`),
  KEY `user_id` (`user_id`),
  KEY `status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `walk_sessions` WRITE;
/*!40000 ALTER TABLE `walk_sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `walk_sessions` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `format_distance_km` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE  FUNCTION `format_distance_km`(`p_distance_meters` DECIMAL(10,2)) RETURNS varchar(20) CHARSET utf8mb4 COLLATE utf8mb4_uca1400_ai_ci
    READS SQL DATA
    DETERMINISTIC
BEGIN
  IF p_distance_meters < 1000 THEN RETURN CONCAT(ROUND(p_distance_meters), ' m');
  ELSEIF p_distance_meters < 10000 THEN RETURN CONCAT(ROUND(p_distance_meters / 1000, 1), ' km');
  ELSE RETURN CONCAT(ROUND(p_distance_meters / 1000), ' km');
  END IF;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `get_incident_danger_level` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE  FUNCTION `get_incident_danger_level`(`p_safety_score` DECIMAL(5,2)) RETURNS varchar(20) CHARSET utf8mb4 COLLATE utf8mb4_uca1400_ai_ci
    READS SQL DATA
    DETERMINISTIC
BEGIN
  IF p_safety_score >= 8.0 THEN RETURN 'safe';
  ELSEIF p_safety_score >= 6.0 THEN RETURN 'moderate';
  ELSEIF p_safety_score >= 4.0 THEN RETURN 'danger';
  ELSE RETURN 'critical';
  END IF;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `haversine_distance` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE  FUNCTION `haversine_distance`(`lat1` DECIMAL(10,8), `lon1` DECIMAL(11,8), `lat2` DECIMAL(10,8), `lon2` DECIMAL(11,8)) RETURNS decimal(10,2)
    READS SQL DATA
    DETERMINISTIC
BEGIN
    DECLARE R DECIMAL(10, 2) DEFAULT 6371; 
    DECLARE dlat DECIMAL(10, 8);
    DECLARE dlon DECIMAL(11, 8);
    DECLARE a DECIMAL(10, 8);
    DECLARE c DECIMAL(10, 8);

    SET dlat = RADIANS(lat2 - lat1);
    SET dlon = RADIANS(lon2 - lon1);
    SET a = SIN(dlat/2) * SIN(dlat/2) +
            COS(RADIANS(lat1)) * COS(RADIANS(lat2)) *
            SIN(dlon/2) * SIN(dlon/2);
    SET c = 2 * ATAN2(SQRT(a), SQRT(1-a));

    RETURN R * c;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP FUNCTION IF EXISTS `update_zone_status` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE  FUNCTION `update_zone_status`(`report_count` INT) RETURNS enum('safe','moderate','unsafe') CHARSET utf8mb4 COLLATE utf8mb4_general_ci
    READS SQL DATA
    DETERMINISTIC
BEGIN
    IF report_count >= 5 THEN
        RETURN 'unsafe';
    ELSEIF report_count >= 3 THEN
        RETURN 'moderate';
    ELSE
        RETURN 'safe';
    END IF;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `calculate_user_safety_score` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE  PROCEDURE `calculate_user_safety_score`(IN `p_user_id` INT)
BEGIN
  WITH report_stats AS (
    SELECT COUNT(*) AS total_reports, SUM(CASE WHEN status='resolved' THEN 1 ELSE 0 END) AS resolved_count, COUNT(DISTINCT category) AS category_diversity FROM incident_reports WHERE user_id = p_user_id
  ), course_stats AS (
    SELECT COUNT(*) AS courses_completed, COALESCE(AVG(rating), 0) AS avg_rating FROM course_enrollments WHERE user_id = p_user_id AND status = 'completed'
  ), response_stats AS (
    SELECT COUNT(*) AS responses_given FROM alert_responses WHERE responder_id = p_user_id
  )
  SELECT p_user_id AS user_id,
    LEAST(10.0, ROUND((r.total_reports * 0.10) + (r.resolved_count * 0.20) + (r.category_diversity * 0.15) + (c.courses_completed * 0.25) + (rs.responses_given * 0.30), 2)) AS engagement_score
  FROM report_stats r, course_stats c, response_stats rs;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `cleanup_old_data` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE  PROCEDURE `cleanup_old_data`()
BEGIN
  DELETE FROM `notifications` WHERE `is_read` = 1 AND `created_at` < DATE_SUB(NOW(), INTERVAL 90 DAY);
  UPDATE `user_sessions` SET `is_active` = 0 WHERE `last_activity` < DATE_SUB(NOW(), INTERVAL 30 DAY) AND `is_active` = 1;
  UPDATE `alerts` SET `is_active` = 0 WHERE `end_time` IS NOT NULL AND `end_time` < NOW() AND `is_active` = 1;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `find_nearby_users` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE  PROCEDURE `find_nearby_users`(IN `alert_lat` DECIMAL(10,8), IN `alert_lng` DECIMAL(11,8), IN `radius_meters` INT, IN `exclude_user_id` INT)
BEGIN
    SELECT
        u.id,
        u.email,
        u.display_name,
        u.current_latitude,
        u.current_longitude,
        ST_Distance_Sphere(
            POINT(u.current_longitude, u.current_latitude),
            POINT(alert_lng, alert_lat)
        ) as distance_meters,
        uas.notify_push,
        uas.notify_sound,
        uas.notify_email
    FROM users u
    LEFT JOIN user_alert_settings uas ON u.id = uas.user_id
    WHERE u.is_online = TRUE
      AND u.current_latitude IS NOT NULL
      AND u.current_longitude IS NOT NULL
      AND u.id != exclude_user_id
      AND (uas.allow_community_alerts IS NULL OR uas.allow_community_alerts = TRUE)
      AND ST_Distance_Sphere(
          POINT(u.current_longitude, u.current_latitude),
          POINT(alert_lng, alert_lat)
      ) <= radius_meters
    ORDER BY distance_meters ASC
    LIMIT 100;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_incident_heatmap_data` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE  PROCEDURE `get_incident_heatmap_data`(IN `p_lat_min` DECIMAL(10,8), IN `p_lat_max` DECIMAL(10,8), IN `p_lng_min` DECIMAL(11,8), IN `p_lng_max` DECIMAL(11,8), IN `p_days_back` INT)
BEGIN
  SELECT ROUND(latitude, 2) AS grid_lat, ROUND(longitude, 2) AS grid_lng, COUNT(*) AS incident_count,
    SUM(CASE WHEN severity='critical' THEN 4 WHEN severity='high' THEN 3 WHEN severity='medium' THEN 2 ELSE 1 END) AS weighted_score,
    get_incident_danger_level(GREATEST(0, 10 - LEAST(10, COUNT(*) * 0.8))) AS zone_danger_level,
    MAX(reported_date) as latest_incident,
    GROUP_CONCAT(DISTINCT category) as categories
  FROM `incident_reports`
  WHERE status != 'disputed' AND latitude BETWEEN p_lat_min AND p_lat_max AND longitude BETWEEN p_lng_min AND p_lng_max AND reported_date >= DATE_SUB(NOW(), INTERVAL p_days_back DAY)
  GROUP BY grid_lat, grid_lng HAVING incident_count > 0 ORDER BY weighted_score DESC LIMIT 500;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_incident_zone` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
DELIMITER ;;
CREATE  PROCEDURE `update_incident_zone`(IN `p_zone_name` VARCHAR(255), IN `p_area_name` VARCHAR(255), IN `p_latitude` DECIMAL(10,8), IN `p_longitude` DECIMAL(11,8), IN `p_incident_date` DATETIME)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_status ENUM('safe', 'moderate', 'unsafe');
    DECLARE v_first_date DATETIME;

    
    SELECT COUNT(*) INTO v_count
    FROM incident_reports
    WHERE location_name COLLATE utf8mb4_unicode_ci = p_zone_name COLLATE utf8mb4_unicode_ci
      AND (latitude BETWEEN p_latitude - 0.01 AND p_latitude + 0.01)
      AND (longitude BETWEEN p_longitude - 0.01 AND p_longitude + 0.01)
      AND status != 'disputed';

    
    SET v_status = update_zone_status(v_count);

    
    SELECT MIN(incident_date) INTO v_first_date
    FROM incident_reports
    WHERE location_name COLLATE utf8mb4_unicode_ci = p_zone_name COLLATE utf8mb4_unicode_ci
      AND (latitude BETWEEN p_latitude - 0.01 AND p_latitude + 0.01)
      AND (longitude BETWEEN p_longitude - 0.01 AND p_longitude + 0.01);

    
    INSERT INTO incident_zones (
        zone_name, area_name, latitude, longitude, location,
        report_count, zone_status, last_incident_date, first_incident_date
    ) VALUES (
        p_zone_name, p_area_name, p_latitude, p_longitude,
        ST_GeomFromText(CONCAT('POINT(', p_longitude, ' ', p_latitude, ')'), 4326),
        v_count, v_status, p_incident_date, COALESCE(v_first_date, p_incident_date)
    )
    ON DUPLICATE KEY UPDATE
        report_count = v_count,
        zone_status = v_status,
        last_incident_date = p_incident_date,
        location = ST_GeomFromText(CONCAT('POINT(', p_longitude, ' ', p_latitude, ')'), 4326),
        updated_at = CURRENT_TIMESTAMP;
END
;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50001 DROP VIEW IF EXISTS `active_users_with_location`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */

/*!50001 VIEW `active_users_with_location` AS select `u`.`id` AS `id`,`u`.`email` AS `email`,`u`.`display_name` AS `display_name`,`u`.`current_latitude` AS `current_latitude`,`u`.`current_longitude` AS `current_longitude`,`u`.`is_online` AS `is_online`,`u`.`last_seen` AS `last_seen`,`uas`.`allow_community_alerts` AS `allow_community_alerts`,`uas`.`alert_radius` AS `alert_radius`,`uas`.`notify_push` AS `notify_push`,`uas`.`notify_sound` AS `notify_sound`,`uas`.`notify_email` AS `notify_email` from (`users` `u` left join `user_alert_settings` `uas` on(`u`.`id` = `uas`.`user_id`)) where `u`.`is_online` = 1 and `u`.`current_latitude` is not null and `u`.`current_longitude` is not null and (`uas`.`allow_community_alerts` is null or `uas`.`allow_community_alerts` = 1) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_incident_zones_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */

/*!50001 VIEW `v_incident_zones_summary` AS select `iz`.`id` AS `id`,`iz`.`zone_name` AS `zone_name`,`iz`.`area_name` AS `area_name`,`iz`.`latitude` AS `latitude`,`iz`.`longitude` AS `longitude`,`iz`.`report_count` AS `report_count`,`iz`.`zone_status` AS `zone_status`,`iz`.`last_incident_date` AS `last_incident_date`,`iz`.`first_incident_date` AS `first_incident_date`,count(`ir`.`id`) AS `total_reports`,count(case when `ir`.`severity` = 'critical' then 1 end) AS `critical_count`,count(case when `ir`.`severity` = 'high' then 1 end) AS `high_count`,count(case when `ir`.`status` = 'resolved' then 1 end) AS `resolved_count` from (`incident_zones` `iz` left join `incident_reports` `ir` on(`ir`.`location_name` collate utf8mb4_unicode_ci = `iz`.`zone_name` collate utf8mb4_unicode_ci and abs(`ir`.`latitude` - `iz`.`latitude`) < 0.01 and abs(`ir`.`longitude` - `iz`.`longitude`) < 0.01 and `ir`.`status` <> 'disputed')) group by `iz`.`id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `vw_active_incidents_with_user`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */

/*!50001 VIEW `vw_active_incidents_with_user` AS select `ir`.`id` AS `id`,`ir`.`title` AS `title`,`ir`.`category` AS `category`,`ir`.`severity` AS `severity`,`ir`.`status` AS `status`,`ir`.`latitude` AS `latitude`,`ir`.`longitude` AS `longitude`,`ir`.`location_name` AS `location_name`,`ir`.`reported_date` AS `reported_date`,case when `ir`.`is_anonymous` = 1 then 'Anonymous' else `u`.`display_name` end AS `reporter_name`,case when `ir`.`is_anonymous` = 1 then NULL else `u`.`email` end AS `reporter_email`,coalesce(`d`.`display_name`,'Unassigned') AS `assigned_to_name` from ((`incident_reports` `ir` join `users` `u` on(`ir`.`user_id` = `u`.`id`)) left join `users` `d` on(`ir`.`assigned_to` = `d`.`id`)) where `ir`.`status` <> 'resolved' order by `ir`.`reported_date` desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `vw_area_danger_rankings`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */

/*!50001 VIEW `vw_area_danger_rankings` AS select `ass`.`id` AS `id`,`ass`.`area_name` AS `area_name`,`ass`.`safety_score` AS `safety_score`,`ass`.`total_incidents` AS `total_incidents`,`get_incident_danger_level`(`ass`.`safety_score`) AS `danger_level`,rank() over ( order by `ass`.`safety_score` desc) AS `safety_rank` from `area_safety_scores` `ass` order by `ass`.`safety_score` desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `vw_monthly_incident_trend`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */

/*!50001 VIEW `vw_monthly_incident_trend` AS select year(`incident_reports`.`reported_date`) AS `report_year`,month(`incident_reports`.`reported_date`) AS `report_month`,`incident_reports`.`category` AS `category`,count(0) AS `incident_count` from `incident_reports` group by year(`incident_reports`.`reported_date`),month(`incident_reports`.`reported_date`),`incident_reports`.`category` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `vw_user_safety_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */

/*!50001 VIEW `vw_user_safety_summary` AS select `u`.`id` AS `user_id`,`u`.`display_name` AS `display_name`,`u`.`email` AS `email`,`u`.`is_admin` AS `is_admin`,`u`.`created_at` AS `member_since`,count(distinct `ir`.`id`) AS `total_reports`,sum(case when `ir`.`status` = 'resolved' then 1 else 0 end) AS `resolved`,round(count(distinct `ir`.`id`) * 0.3 + count(distinct `ce`.`id`) * 0.5,1) AS `safety_engagement_score`,rank() over ( order by count(distinct `ir`.`id`) * 0.3 + count(distinct `ce`.`id`) * 0.5 desc) AS `community_rank`,percent_rank() over ( order by count(distinct `ir`.`id`) * 0.3 + count(distinct `ce`.`id`) * 0.5) AS `percentile` from ((`users` `u` left join `incident_reports` `ir` on(`u`.`id` = `ir`.`user_id`)) left join `course_enrollments` `ce` on(`u`.`id` = `ce`.`user_id` and `ce`.`status` = 'completed')) group by `u`.`id`,`u`.`display_name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

