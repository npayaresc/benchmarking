/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `ic_transaction_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `matching_group_id` bigint unsigned DEFAULT NULL,
  `ic_company_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `comment` text COLLATE utf8mb4_unicode_ci,
  `is_generated` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ic_transaction_lines_hash_unique` (`hash`),
  UNIQUE KEY `dossier_id_extref_matching_group_id` (`dossier_id`,`extref`,`matching_group_id`),
  KEY `type` (`type`),
  KEY `ic_transaction_lines_ic_company_id_foreign` (`ic_company_id`),
  KEY `dossier_id_account_extref` (`dossier_id`,`account_extref`),
  CONSTRAINT `ic_transaction_lines_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ic_transaction_lines_ic_company_id_foreign` FOREIGN KEY (`ic_company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
