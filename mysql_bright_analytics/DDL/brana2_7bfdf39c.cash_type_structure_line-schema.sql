/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `cash_type_structure_line` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cash_type_id` bigint unsigned NOT NULL,
  `structure_line_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cash_type_id_structure_line_id` (`cash_type_id`,`structure_line_id`),
  KEY `cash_type_structure_line_cash_type_id_foreign` (`cash_type_id`),
  KEY `cash_type_structure_line_structure_line_id_foreign` (`structure_line_id`),
  CONSTRAINT `cash_type_structure_line_cash_type_id_foreign` FOREIGN KEY (`cash_type_id`) REFERENCES `cash_types` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cash_type_structure_line_structure_line_id_foreign` FOREIGN KEY (`structure_line_id`) REFERENCES `structure_lines` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
