/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `mapping_line_suggestions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `mapping_id` bigint unsigned NOT NULL,
  `mapping_line_id` bigint unsigned NOT NULL,
  `structure_line_id` bigint unsigned NOT NULL,
  `probability` double(10,8) unsigned NOT NULL,
  `original_ai_probability` decimal(10,8) unsigned NOT NULL DEFAULT '0.00000000',
  `original_mapping_line_id` bigint unsigned DEFAULT NULL,
  `source` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ai',
  `meta` json DEFAULT NULL,
  `is_refresh_needed` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `mapping_id_mapping_line_id_structure_line_id` (`mapping_id`,`mapping_line_id`,`structure_line_id`),
  KEY `mapping_line_ai_suggestions_structure_line_id_foreign` (`structure_line_id`),
  CONSTRAINT `mapping_line_suggestions_mapping_id_foreign` FOREIGN KEY (`mapping_id`) REFERENCES `mappings` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `mapping_line_suggestions_structure_id_foreign` FOREIGN KEY (`structure_line_id`) REFERENCES `structure_lines` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=434305 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
