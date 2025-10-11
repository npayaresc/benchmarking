/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `widgets` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `view_id` bigint unsigned DEFAULT NULL,
  `fact_data_set_id` bigint unsigned DEFAULT NULL,
  `v1_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `date_data_set_id` bigint unsigned DEFAULT NULL,
  `date_table_column_id` bigint unsigned DEFAULT NULL,
  `pop_up_view_id` bigint unsigned DEFAULT NULL,
  `type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `info` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `data` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `has_view_segments` tinyint(1) NOT NULL DEFAULT '1',
  `is_advanced` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `widgets_created_by_foreign` (`created_by`),
  KEY `widgets_updated_by_foreign` (`updated_by`),
  KEY `widgets_view_id_foreign` (`view_id`),
  KEY `widgets_fact_data_set_id_foreign` (`fact_data_set_id`),
  KEY `widgets_date_data_set_id_foreign` (`date_data_set_id`),
  KEY `widgets_date_table_column_id_foreign` (`date_table_column_id`),
  KEY `widgets_pop_up_view_id_foreign` (`pop_up_view_id`),
  CONSTRAINT `widgets_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `widgets_date_data_set_id_foreign` FOREIGN KEY (`date_data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `widgets_date_table_column_id_foreign` FOREIGN KEY (`date_table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `widgets_fact_data_set_id_foreign` FOREIGN KEY (`fact_data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `widgets_pop_up_view_id_foreign` FOREIGN KEY (`pop_up_view_id`) REFERENCES `views` (`id`) ON DELETE SET NULL,
  CONSTRAINT `widgets_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `widgets_view_id_foreign` FOREIGN KEY (`view_id`) REFERENCES `views` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=865 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
