/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `widget_columns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `widget_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned DEFAULT NULL,
  `table_column_id` bigint unsigned DEFAULT NULL,
  `structure_level_id` bigint unsigned DEFAULT NULL,
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_dir` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `aggregate` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `source` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'table_column',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `widget_columns_created_by_foreign` (`created_by`),
  KEY `widget_columns_updated_by_foreign` (`updated_by`),
  KEY `widget_columns_widget_id_foreign` (`widget_id`),
  KEY `widget_columns_data_set_id_foreign` (`data_set_id`),
  KEY `widget_columns_table_column_id_foreign` (`table_column_id`),
  KEY `widget_columns_structure_level_id_foreign` (`structure_level_id`),
  CONSTRAINT `widget_columns_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `widget_columns_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `widget_columns_structure_level_id_foreign` FOREIGN KEY (`structure_level_id`) REFERENCES `structure_levels` (`id`) ON DELETE CASCADE,
  CONSTRAINT `widget_columns_table_column_id_foreign` FOREIGN KEY (`table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `widget_columns_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `widget_columns_widget_id_foreign` FOREIGN KEY (`widget_id`) REFERENCES `widgets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=453 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
