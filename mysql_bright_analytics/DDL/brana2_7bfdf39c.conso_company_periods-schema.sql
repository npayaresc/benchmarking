/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `conso_company_periods` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `conso_group_id` bigint unsigned NOT NULL,
  `conso_period_id` bigint unsigned NOT NULL,
  `company_id` bigint unsigned NOT NULL,
  `shareholder_id` bigint unsigned DEFAULT NULL,
  `conso_method` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'management',
  `control_percentage` decimal(20,4) NOT NULL,
  `ownership_percentage` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `minority_percentage` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `is_shareholder` tinyint(1) NOT NULL DEFAULT '0',
  `is_ownership_percentage_manual` tinyint(1) NOT NULL DEFAULT '0',
  `is_minority_percentage_manual` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `conso_group_id_conso_period_id_company_id_shareholder_id` (`conso_group_id`,`conso_period_id`,`company_id`,`shareholder_id`),
  KEY `conso_company_periods_created_by_foreign` (`created_by`),
  KEY `conso_company_periods_updated_by_foreign` (`updated_by`),
  KEY `conso_company_periods_conso_period_id_foreign` (`conso_period_id`),
  KEY `conso_company_id_conso_period_id` (`conso_period_id`),
  KEY `conso_company_periods_shareholder_id_foreign` (`shareholder_id`),
  KEY `conso_company_periods_company_id_foreign` (`company_id`),
  CONSTRAINT `conso_company_periods_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_company_periods_conso_group_id_foreign` FOREIGN KEY (`conso_group_id`) REFERENCES `conso_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_company_periods_conso_period_id_foreign` FOREIGN KEY (`conso_period_id`) REFERENCES `conso_periods` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_company_periods_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `conso_company_periods_shareholder_id_foreign` FOREIGN KEY (`shareholder_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_company_periods_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=721 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
