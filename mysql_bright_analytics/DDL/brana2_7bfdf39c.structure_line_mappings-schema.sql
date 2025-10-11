/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `structure_line_mappings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `parent_structure_line_id` bigint unsigned NOT NULL,
  `structure_line_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `structure_line_mappings_parent_structure_line_id_foreign` (`parent_structure_line_id`),
  KEY `structure_line_mappings_structure_line_id_foreign` (`structure_line_id`),
  CONSTRAINT `structure_line_mappings_parent_structure_line_id_foreign` FOREIGN KEY (`parent_structure_line_id`) REFERENCES `structure_lines` (`id`) ON DELETE CASCADE,
  CONSTRAINT `structure_line_mappings_structure_line_id_foreign` FOREIGN KEY (`structure_line_id`) REFERENCES `structure_lines` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=79 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
