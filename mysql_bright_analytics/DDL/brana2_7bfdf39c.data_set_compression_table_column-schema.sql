/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_set_compression_table_column` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_compression_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned DEFAULT NULL,
  `table_column_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `data_set_compression_id_data_set_id_table_column_id` (`data_set_compression_id`,`data_set_id`,`table_column_id`),
  KEY `ds_compression_table_column_data_set_compression_id_foreign` (`data_set_compression_id`),
  KEY `ds_compression_table_column_table_column_id_foreign` (`table_column_id`),
  KEY `ds_compression_table_column_data_set_id_foreign` (`data_set_id`),
  CONSTRAINT `ds_compression_table_column_data_set_compression_id_foreign` FOREIGN KEY (`data_set_compression_id`) REFERENCES `data_set_compressions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ds_compression_table_column_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ds_compression_table_column_table_column_id_foreign` FOREIGN KEY (`table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=94 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
