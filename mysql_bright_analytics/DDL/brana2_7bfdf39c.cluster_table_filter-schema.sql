/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `cluster_table_filter` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cluster_table_id` bigint unsigned NOT NULL,
  `filter_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cluster_table_id_filter_id` (`cluster_table_id`,`filter_id`),
  KEY `cluster_table_filter_cluster_table_id_foreign` (`cluster_table_id`),
  KEY `cluster_table_filter_filter_id_foreign` (`filter_id`),
  CONSTRAINT `cluster_table_filter_cluster_table_id_foreign` FOREIGN KEY (`cluster_table_id`) REFERENCES `cluster_tables` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cluster_table_filter_filter_id_foreign` FOREIGN KEY (`filter_id`) REFERENCES `filters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=45 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
