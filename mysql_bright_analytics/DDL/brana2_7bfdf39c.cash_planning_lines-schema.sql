/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `cash_planning_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cash_planning_id` bigint unsigned NOT NULL,
  `value` decimal(20,4) NOT NULL,
  `document_date` date NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cash_planning_lines_cash_planning_id_foreign` (`cash_planning_id`),
  CONSTRAINT `cash_planning_lines_cash_planning_id_foreign` FOREIGN KEY (`cash_planning_id`) REFERENCES `cash_plannings` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
