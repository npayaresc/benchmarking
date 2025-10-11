/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `currency_reporting_currency` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `reporting_currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `source` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_main_currency` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `currency_code_reporting_currency_code` (`currency_code`,`reporting_currency_code`),
  KEY `currency_reporting_currency_created_by_foreign` (`created_by`),
  KEY `currency_reporting_currency_updated_by_foreign` (`updated_by`),
  KEY `currency_reporting_currency_reporting_currency_code_foreign` (`reporting_currency_code`),
  CONSTRAINT `currency_reporting_currency_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `currency_reporting_currency_currency_code_foreign` FOREIGN KEY (`currency_code`) REFERENCES `currencies` (`code`) ON DELETE CASCADE,
  CONSTRAINT `currency_reporting_currency_reporting_currency_code_foreign` FOREIGN KEY (`reporting_currency_code`) REFERENCES `currencies` (`code`) ON DELETE CASCADE,
  CONSTRAINT `currency_reporting_currency_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
