/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `dimension_labels` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dimension_id` bigint unsigned NOT NULL,
  `table_column_id` bigint unsigned NOT NULL,
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `dimension_labels_created_by_foreign` (`created_by`),
  KEY `dimension_labels_updated_by_foreign` (`updated_by`),
  KEY `dimension_labels_dimension_id_foreign` (`dimension_id`),
  KEY `dimension_labels_table_column_id_foreign` (`table_column_id`),
  CONSTRAINT `dimension_labels_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `dimension_labels_dimension_id_foreign` FOREIGN KEY (`dimension_id`) REFERENCES `dimensions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `dimension_labels_table_column_id_foreign` FOREIGN KEY (`table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `dimension_labels_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
