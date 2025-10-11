/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `aging_terms` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `model_type` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `model_id` int unsigned NOT NULL,
  `is_archived` tinyint(1) NOT NULL DEFAULT '0',
  `archived_period` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'due_date',
  `archived_days` int NOT NULL DEFAULT '0',
  `is_outdated` tinyint(1) NOT NULL DEFAULT '0',
  `outdated_period` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'today',
  `outdated_days` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `model_type_model_id` (`model_type`,`model_id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
