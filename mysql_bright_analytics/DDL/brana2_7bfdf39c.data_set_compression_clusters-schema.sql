/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_set_compression_clusters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_compression_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `table_compression_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `data_set_compression_clusters_data_set_compression_id_foreign` (`data_set_compression_id`),
  KEY `data_set_compression_clusters_data_set_id_foreign` (`data_set_id`),
  KEY `data_set_compression_clusters_table_compression_id_foreign` (`table_compression_id`),
  CONSTRAINT `data_set_compression_clusters_data_set_compression_id_foreign` FOREIGN KEY (`data_set_compression_id`) REFERENCES `data_set_compressions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_set_compression_clusters_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_set_compression_clusters_table_compression_id_foreign` FOREIGN KEY (`table_compression_id`) REFERENCES `table_compressions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=362 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
