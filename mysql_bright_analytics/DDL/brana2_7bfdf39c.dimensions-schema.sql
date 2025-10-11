/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `dimensions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_id` bigint unsigned DEFAULT NULL,
  `group_by_table_column_id` bigint unsigned DEFAULT NULL,
  `sort_by_table_column_id` bigint unsigned DEFAULT NULL,
  `sort_dir` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'asc',
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `has_dossier_dependency` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `dimensions_name_unique` (`name`),
  KEY `dimensions_created_by_foreign` (`created_by`),
  KEY `dimensions_updated_by_foreign` (`updated_by`),
  KEY `dimensions_data_set_id_foreign` (`data_set_id`),
  KEY `dimensions_group_by_table_column_id_foreign` (`group_by_table_column_id`),
  KEY `dimensions_sort_by_table_column_id_foreign` (`sort_by_table_column_id`),
  CONSTRAINT `dimensions_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `dimensions_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `dimensions_group_by_table_column_id_foreign` FOREIGN KEY (`group_by_table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `dimensions_sort_by_table_column_id_foreign` FOREIGN KEY (`sort_by_table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `dimensions_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
