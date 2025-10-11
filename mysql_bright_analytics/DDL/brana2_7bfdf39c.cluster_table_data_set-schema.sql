/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `cluster_table_data_set` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cluster_table_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `is_via_date_column` tinyint(1) NOT NULL,
  `is_via_filter` tinyint(1) NOT NULL,
  `is_via_dimension_filter` tinyint(1) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cluster_table_id_data_set_id` (`cluster_table_id`,`data_set_id`),
  KEY `cluster_table_data_set_cluster_table_id_foreign` (`cluster_table_id`),
  KEY `cluster_table_data_set_data_set_id_foreign` (`data_set_id`),
  CONSTRAINT `cluster_table_data_set_cluster_table_id_foreign` FOREIGN KEY (`cluster_table_id`) REFERENCES `cluster_tables` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cluster_table_data_set_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=390883 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
