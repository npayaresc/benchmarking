/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `cluster_table_columns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cluster_table_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `table_column_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cluster_table_columns_cluster_table_id_foreign` (`cluster_table_id`),
  KEY `cluster_table_columns_data_set_id_foreign` (`data_set_id`),
  KEY `cluster_table_columns_table_column_id_foreign` (`table_column_id`),
  CONSTRAINT `cluster_table_columns_cluster_table_id_foreign` FOREIGN KEY (`cluster_table_id`) REFERENCES `cluster_tables` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cluster_table_columns_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cluster_table_columns_table_column_id_foreign` FOREIGN KEY (`table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=731 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
