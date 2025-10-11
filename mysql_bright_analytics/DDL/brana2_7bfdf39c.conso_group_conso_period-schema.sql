/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `conso_group_conso_period` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `conso_group_id` bigint unsigned NOT NULL,
  `conso_period_id` bigint unsigned NOT NULL,
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `conso_group_conso_period_conso_group_id_conso_period_id_unique` (`conso_group_id`,`conso_period_id`),
  KEY `conso_group_conso_period_created_by_foreign` (`created_by`),
  KEY `conso_group_conso_period_updated_by_foreign` (`updated_by`),
  KEY `conso_group_conso_period_conso_period_id_foreign` (`conso_period_id`),
  CONSTRAINT `conso_group_conso_period_conso_group_id_foreign` FOREIGN KEY (`conso_group_id`) REFERENCES `conso_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_group_conso_period_conso_period_id_foreign` FOREIGN KEY (`conso_period_id`) REFERENCES `conso_periods` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_group_conso_period_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `conso_group_conso_period_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=796 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
