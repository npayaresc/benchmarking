/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `comment_data_set_columns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `comment_data_set_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `table_column_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `comment_data_set_columns_comment_data_set_id_foreign` (`comment_data_set_id`),
  KEY `comment_data_set_columns_data_set_id_foreign` (`data_set_id`),
  KEY `comment_data_set_columns_table_column_id_foreign` (`table_column_id`),
  CONSTRAINT `comment_data_set_columns_comment_data_set_id_foreign` FOREIGN KEY (`comment_data_set_id`) REFERENCES `comment_data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `comment_data_set_columns_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `comment_data_set_columns_table_column_id_foreign` FOREIGN KEY (`table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
