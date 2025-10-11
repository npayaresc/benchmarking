/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `ratios` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `metric_group_id` bigint unsigned DEFAULT NULL,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `structure_type` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `format` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'amount',
  `decimals` tinyint unsigned NOT NULL DEFAULT '0',
  `currency_rate_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_average_currency_rate_used` tinyint(1) NOT NULL DEFAULT '0',
  `is_ad_hoc` tinyint unsigned NOT NULL DEFAULT '0',
  `is_formatting_inherited` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Ad hoc ratios can inherit their formatting from the 1st measure/ratio.',
  `is_summation_allowed` tinyint(1) NOT NULL DEFAULT '0',
  `is_protected` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ratios_created_by_foreign` (`created_by`),
  KEY `ratios_updated_by_foreign` (`updated_by`),
  KEY `ratios_metric_group_id_foreign` (`metric_group_id`),
  CONSTRAINT `ratios_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `ratios_metric_group_id_foreign` FOREIGN KEY (`metric_group_id`) REFERENCES `metric_groups` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `ratios_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=5603 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
