/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `cluster_table_sources` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cluster_table_id` bigint unsigned NOT NULL,
  `date_data_set_id` bigint unsigned DEFAULT NULL,
  `date_table_column_id` bigint unsigned DEFAULT NULL,
  `fact_data_set_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cluster_table_sources_cluster_table_id_foreign` (`cluster_table_id`),
  KEY `cluster_table_sources_date_data_set_id_foreign` (`date_data_set_id`),
  KEY `cluster_table_sources_date_table_column_id_foreign` (`date_table_column_id`),
  KEY `cluster_table_sources_fact_data_set_id_foreign` (`fact_data_set_id`),
  CONSTRAINT `cluster_table_sources_cluster_table_id_foreign` FOREIGN KEY (`cluster_table_id`) REFERENCES `cluster_tables` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cluster_table_sources_date_data_set_id_foreign` FOREIGN KEY (`date_data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cluster_table_sources_date_table_column_id_foreign` FOREIGN KEY (`date_table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cluster_table_sources_fact_data_set_id_foreign` FOREIGN KEY (`fact_data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=483 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
