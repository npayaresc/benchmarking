/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `mapping_template_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `mapping_template_id` bigint unsigned DEFAULT NULL,
  `dimension_label_id` bigint unsigned NOT NULL,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `operator` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'equals_to',
  `value1` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `value2` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_ignored` tinyint(1) NOT NULL DEFAULT '0',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `mapping_template_lines_mapping_template_id_foreign` (`mapping_template_id`),
  KEY `mapping_template_lines_dimension_label_id_foreign` (`dimension_label_id`),
  KEY `mapping_template_lines_structure_line_id_foreign` (`structure_line_id`),
  CONSTRAINT `mapping_template_lines_dimension_label_id_foreign` FOREIGN KEY (`dimension_label_id`) REFERENCES `dimension_labels` (`id`) ON DELETE CASCADE,
  CONSTRAINT `mapping_template_lines_mapping_template_id_foreign` FOREIGN KEY (`mapping_template_id`) REFERENCES `mapping_templates` (`id`) ON DELETE CASCADE,
  CONSTRAINT `mapping_template_lines_structure_line_id_foreign` FOREIGN KEY (`structure_line_id`) REFERENCES `structure_lines` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=121 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
