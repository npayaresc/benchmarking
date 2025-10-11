/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `structure_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `structure_level_id` bigint unsigned NOT NULL,
  `parent_id` bigint unsigned DEFAULT NULL,
  `ratio_id` bigint unsigned DEFAULT NULL,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `style` json NOT NULL,
  `is_extra` tinyint(1) NOT NULL DEFAULT '0',
  `is_budget` tinyint(1) NOT NULL DEFAULT '0',
  `is_conso` tinyint(1) NOT NULL DEFAULT '0',
  `is_drill_down_restriction_enabled` tinyint(1) NOT NULL DEFAULT '0',
  `is_drill_down_restriction_denied` tinyint(1) NOT NULL DEFAULT '1',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `structure_lines_structure_level_id_foreign` (`structure_level_id`),
  KEY `structure_lines_parent_id_foreign` (`parent_id`),
  KEY `structure_lines_ratio_id_foreign` (`ratio_id`),
  CONSTRAINT `structure_lines_parent_id_foreign` FOREIGN KEY (`parent_id`) REFERENCES `structure_lines` (`id`) ON DELETE CASCADE,
  CONSTRAINT `structure_lines_ratio_id_foreign` FOREIGN KEY (`ratio_id`) REFERENCES `ratios` (`id`) ON DELETE SET NULL,
  CONSTRAINT `structure_lines_structure_level_id_foreign` FOREIGN KEY (`structure_level_id`) REFERENCES `structure_levels` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=593 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
