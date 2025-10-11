/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `thread_model_filters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `model_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'App\\Models\\ThreadComment',
  `model_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `table_column_id` bigint unsigned NOT NULL,
  `data_limitation_id` bigint unsigned DEFAULT NULL,
  `value` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `label` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cell_comment_filters_created_by_foreign` (`created_by`),
  KEY `cell_comment_filters_updated_by_foreign` (`updated_by`),
  KEY `cell_comment_filters_cell_comment_id_foreign` (`model_id`),
  KEY `cell_comment_filters_data_set_id_foreign` (`data_set_id`),
  KEY `cell_comment_filters_table_column_id_foreign` (`table_column_id`),
  KEY `thread_comment_filters_data_limitation_id_foreign` (`data_limitation_id`),
  CONSTRAINT `cell_comment_filters_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `cell_comment_filters_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cell_comment_filters_table_column_id_foreign` FOREIGN KEY (`table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cell_comment_filters_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `thread_comment_filters_data_limitation_id_foreign` FOREIGN KEY (`data_limitation_id`) REFERENCES `data_limitations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
