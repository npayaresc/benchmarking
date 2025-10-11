/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `table_column_table_compression` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `table_column_id` bigint unsigned NOT NULL,
  `table_compression_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `table_column_id_table_compression_id` (`table_column_id`,`table_compression_id`),
  KEY `table_column_table_compression_table_column_id` (`table_column_id`),
  KEY `table_column_table_compression_table_compression_id` (`table_compression_id`),
  CONSTRAINT `table_column_table_compression_table_column_id` FOREIGN KEY (`table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `table_column_table_compression_table_compression_id` FOREIGN KEY (`table_compression_id`) REFERENCES `table_compressions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
