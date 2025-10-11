/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `account_group_structure_line` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `account_group_id` bigint unsigned NOT NULL,
  `structure_line_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `account_group_id_structure_line_id` (`account_group_id`,`structure_line_id`),
  KEY `account_group_structure_line_account_group_id_foreign` (`account_group_id`),
  KEY `account_group_structure_line_structure_line_id_foreign` (`structure_line_id`),
  CONSTRAINT `account_group_structure_line_account_group_id_foreign` FOREIGN KEY (`account_group_id`) REFERENCES `account_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `account_group_structure_line_structure_line_id_foreign` FOREIGN KEY (`structure_line_id`) REFERENCES `structure_lines` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
