/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `conso_company_period_subtotals` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `app_id` bigint unsigned NOT NULL,
  `company_id` bigint unsigned NOT NULL,
  `shareholder_id` bigint unsigned DEFAULT NULL,
  `conso_group_id` bigint unsigned NOT NULL,
  `conso_period_id` bigint unsigned NOT NULL,
  `conso_method` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'management',
  `control_percentage` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `ownership_percentage` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `minority_percentage` decimal(20,4) NOT NULL DEFAULT '0.0000',
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_id_conso_group_id_conso_period_id_company_id_shareholder_id` (`app_id`,`conso_group_id`,`conso_period_id`,`company_id`,`shareholder_id`),
  KEY `conso_company_period_subtotals_company_id_foreign` (`company_id`),
  KEY `conso_company_period_subtotals_shareholder_id_foreign` (`shareholder_id`),
  KEY `conso_company_period_subtotals_conso_group_id_foreign` (`conso_group_id`),
  KEY `conso_company_period_subtotals_conso_period_id_foreign` (`conso_period_id`),
  CONSTRAINT `conso_company_period_subtotals_app_id_foreign` FOREIGN KEY (`app_id`) REFERENCES `apps` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_company_period_subtotals_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_company_period_subtotals_conso_group_id_foreign` FOREIGN KEY (`conso_group_id`) REFERENCES `conso_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_company_period_subtotals_conso_period_id_foreign` FOREIGN KEY (`conso_period_id`) REFERENCES `conso_periods` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_company_period_subtotals_shareholder_id_foreign` FOREIGN KEY (`shareholder_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=112177 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
