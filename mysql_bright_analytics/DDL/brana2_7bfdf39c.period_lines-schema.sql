/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `period_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `period_id` bigint unsigned NOT NULL,
  `fact_data_set_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned DEFAULT NULL,
  `table_column_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `period_lines_period_id_fact_data_set_id_unique` (`period_id`,`fact_data_set_id`),
  KEY `period_lines_created_by_foreign` (`created_by`),
  KEY `period_lines_updated_by_foreign` (`updated_by`),
  KEY `period_lines_fact_data_set_id_foreign` (`fact_data_set_id`),
  KEY `period_lines_data_set_id_foreign` (`data_set_id`),
  KEY `period_lines_table_column_id_foreign` (`table_column_id`),
  CONSTRAINT `period_lines_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `period_lines_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `period_lines_fact_data_set_id_foreign` FOREIGN KEY (`fact_data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `period_lines_period_id_foreign` FOREIGN KEY (`period_id`) REFERENCES `periods` (`id`) ON DELETE CASCADE,
  CONSTRAINT `period_lines_table_column_id_foreign` FOREIGN KEY (`table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE SET NULL,
  CONSTRAINT `period_lines_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
