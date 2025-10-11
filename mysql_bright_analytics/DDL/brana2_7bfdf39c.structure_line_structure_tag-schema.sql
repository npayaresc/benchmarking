/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `structure_line_structure_tag` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `structure_line_id` bigint unsigned NOT NULL,
  `structure_tag_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `structure_line_id_structure_tag_id` (`structure_line_id`,`structure_tag_id`),
  KEY `structure_line_structure_tag_created_by_foreign` (`created_by`),
  KEY `structure_line_structure_tag_updated_by_foreign` (`updated_by`),
  KEY `structure_line_structure_tag_structure_line_id_foreign` (`structure_line_id`),
  KEY `structure_line_structure_tag_structure_tag_id_foreign` (`structure_tag_id`),
  CONSTRAINT `structure_line_structure_tag_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `structure_line_structure_tag_structure_line_id_foreign` FOREIGN KEY (`structure_line_id`) REFERENCES `structure_lines` (`id`) ON DELETE CASCADE,
  CONSTRAINT `structure_line_structure_tag_structure_tag_id_foreign` FOREIGN KEY (`structure_tag_id`) REFERENCES `structure_tags` (`id`) ON DELETE CASCADE,
  CONSTRAINT `structure_line_structure_tag_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
