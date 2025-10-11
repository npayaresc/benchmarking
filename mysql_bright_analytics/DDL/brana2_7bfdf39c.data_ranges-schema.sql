/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_ranges` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `model_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint unsigned NOT NULL,
  `year_offset` smallint NOT NULL DEFAULT '0',
  `period_offset` smallint NOT NULL DEFAULT '0',
  `summation` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `summation_offset` smallint NOT NULL DEFAULT '0',
  `interval` smallint NOT NULL DEFAULT '-12',
  `interval_period` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'month',
  `reset_period` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `period_range_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `use_calendar_range_filter` tinyint(1) NOT NULL DEFAULT '0',
  `has_ignore_row_dimensions` tinyint(1) NOT NULL DEFAULT '0',
  `has_ignore_column_dimensions` tinyint(1) NOT NULL DEFAULT '0',
  `has_ignore_dimension_filters` tinyint(1) NOT NULL DEFAULT '0',
  `has_custom_period_range_type` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `model_type_model_id` (`model_type`,`model_id`),
  KEY `data_ranges_created_by_foreign` (`created_by`),
  KEY `data_ranges_updated_by_foreign` (`updated_by`),
  CONSTRAINT `data_ranges_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `data_ranges_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=17360 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
