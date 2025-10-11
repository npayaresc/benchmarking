/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `conso_equity_amortization_groups` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `conso_equity_id` bigint unsigned NOT NULL,
  `ref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `pl_gl_account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `bs_gl_account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `has_amortization` tinyint(1) NOT NULL DEFAULT '0',
  `has_deferred_tax_rate` tinyint(1) NOT NULL DEFAULT '0',
  `deferred_tax_rate` decimal(20,4) DEFAULT '0.0000',
  `periodicity_interval` smallint unsigned NOT NULL DEFAULT '1',
  `periodicity_start_date` date DEFAULT NULL,
  `periodicity_end_date` date DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `conso_equity_amortization_groups_created_by_foreign` (`created_by`),
  KEY `conso_equity_amortization_groups_updated_by_foreign` (`updated_by`),
  KEY `conso_equity_amortization_groups_conso_equity_id_foreign` (`conso_equity_id`),
  CONSTRAINT `conso_equity_amortization_groups_conso_equity_id_foreign` FOREIGN KEY (`conso_equity_id`) REFERENCES `conso_equities` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_equity_amortization_groups_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `conso_equity_amortization_groups_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
