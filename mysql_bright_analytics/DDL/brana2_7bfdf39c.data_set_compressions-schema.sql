/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_set_compressions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `parent_id` bigint unsigned DEFAULT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `date_data_set_id` bigint unsigned NOT NULL,
  `date_table_column_id` bigint unsigned NOT NULL,
  `structure_id` bigint unsigned DEFAULT NULL,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `v1_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `table_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `records_count` int unsigned NOT NULL DEFAULT '0',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `recreate_table` tinyint(1) NOT NULL DEFAULT '0',
  `structure_compression_level` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'structure_line_id',
  `structure_cashflow_type` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pl',
  `last_processed_at` timestamp NULL DEFAULT NULL,
  `last_duration_ms` int unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `data_set_compressions_data_set_id_foreign` (`data_set_id`),
  KEY `data_set_compressions_date_data_set_id_foreign` (`date_data_set_id`),
  KEY `data_set_compressions_date_table_column_id_foreign` (`date_table_column_id`),
  KEY `data_set_compressions_structure_id_foreign` (`structure_id`),
  KEY `data_set_compressions_parent_id_foreign` (`parent_id`),
  CONSTRAINT `data_set_compressions_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_set_compressions_date_data_set_id_foreign` FOREIGN KEY (`date_data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_set_compressions_date_table_column_id_foreign` FOREIGN KEY (`date_table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_set_compressions_parent_id_foreign` FOREIGN KEY (`parent_id`) REFERENCES `data_set_compressions` (`id`) ON DELETE SET NULL,
  CONSTRAINT `data_set_compressions_structure_id_foreign` FOREIGN KEY (`structure_id`) REFERENCES `structures` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=49 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
