/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `threads` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `widget_id` bigint unsigned NOT NULL,
  `calendar_period_grouping_id` bigint unsigned DEFAULT NULL,
  `budget_scenario_id` bigint unsigned DEFAULT NULL,
  `budget_status_id` bigint unsigned DEFAULT NULL,
  `conso_group_id` bigint unsigned DEFAULT NULL,
  `min_date` date DEFAULT NULL,
  `max_date` date DEFAULT NULL,
  `column_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `row_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `date_range` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cells_created_by_foreign` (`created_by`),
  KEY `cells_updated_by_foreign` (`updated_by`),
  KEY `cells_widget_id_foreign` (`widget_id`),
  KEY `cells_calendar_period_grouping_id_foreign` (`calendar_period_grouping_id`),
  KEY `cells_budget_scenario_id_foreign` (`budget_scenario_id`),
  KEY `cells_budget_status_id_foreign` (`budget_status_id`),
  KEY `threads_conso_group_id_foreign` (`conso_group_id`),
  CONSTRAINT `cells_budget_scenario_id_foreign` FOREIGN KEY (`budget_scenario_id`) REFERENCES `budget_scenarios` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cells_budget_status_id_foreign` FOREIGN KEY (`budget_status_id`) REFERENCES `budget_statuses` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cells_calendar_period_grouping_id_foreign` FOREIGN KEY (`calendar_period_grouping_id`) REFERENCES `calendar_period_groupings` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cells_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `cells_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `cells_widget_id_foreign` FOREIGN KEY (`widget_id`) REFERENCES `widgets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `threads_conso_group_id_foreign` FOREIGN KEY (`conso_group_id`) REFERENCES `conso_groups` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=117 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
