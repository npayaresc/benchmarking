/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `table_column_input_options` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `table_column_id` bigint unsigned NOT NULL,
  `label` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `table_column_input_options_created_by_foreign` (`created_by`),
  KEY `table_column_input_options_updated_by_foreign` (`updated_by`),
  KEY `table_column_input_options_table_column_id_foreign` (`table_column_id`),
  CONSTRAINT `table_column_input_options_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `table_column_input_options_table_column_id_foreign` FOREIGN KEY (`table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `table_column_input_options_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
