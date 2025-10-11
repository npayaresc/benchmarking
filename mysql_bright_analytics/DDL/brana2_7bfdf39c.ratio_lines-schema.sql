/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `ratio_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ratio_id` bigint unsigned NOT NULL,
  `measure_id` bigint unsigned DEFAULT NULL,
  `sub_ratio_id` bigint unsigned DEFAULT NULL,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `structure_tag_id` bigint unsigned DEFAULT NULL,
  `action` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '+',
  `aggregate` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'value',
  `value` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `left_parentheses` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `right_parentheses` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `ratio_lines_ratio_id_foreign` (`ratio_id`),
  KEY `ratio_lines_measure_id_foreign` (`measure_id`),
  KEY `ratio_lines_sub_ratio_id_foreign` (`sub_ratio_id`),
  KEY `ratio_lines_structure_line_id_foreign` (`structure_line_id`),
  KEY `ratio_lines_structure_tag_id_foreign` (`structure_tag_id`),
  CONSTRAINT `ratio_lines_measure_id_foreign` FOREIGN KEY (`measure_id`) REFERENCES `measures` (`id`) ON DELETE SET NULL,
  CONSTRAINT `ratio_lines_ratio_id_foreign` FOREIGN KEY (`ratio_id`) REFERENCES `ratios` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ratio_lines_structure_line_id_foreign` FOREIGN KEY (`structure_line_id`) REFERENCES `structure_lines` (`id`) ON DELETE SET NULL,
  CONSTRAINT `ratio_lines_structure_tag_id_foreign` FOREIGN KEY (`structure_tag_id`) REFERENCES `structure_tags` (`id`) ON DELETE SET NULL,
  CONSTRAINT `ratio_lines_sub_ratio_id_foreign` FOREIGN KEY (`sub_ratio_id`) REFERENCES `ratios` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=17947 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
