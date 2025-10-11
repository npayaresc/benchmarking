/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `company_transactions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned DEFAULT NULL,
  `shareholder_id` bigint unsigned DEFAULT NULL,
  `participant_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned DEFAULT NULL,
  `gl_account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `shareholder_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `participant_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `date` date NOT NULL,
  `financial_rights` int NOT NULL DEFAULT '0',
  `voting_rights` int NOT NULL DEFAULT '0',
  `transaction_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_issued` tinyint(1) NOT NULL DEFAULT '0',
  `value` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `amount` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `company_transactions_created_by_foreign` (`created_by`),
  KEY `company_transactions_updated_by_foreign` (`updated_by`),
  KEY `company_transactions_company_id_foreign` (`company_id`),
  KEY `company_transactions_shareholder_id_foreign` (`shareholder_id`),
  KEY `company_transactions_participant_id_foreign` (`participant_id`),
  KEY `company_transactions_dossier_id_foreign` (`dossier_id`),
  CONSTRAINT `company_transactions_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `company_transactions_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `company_transactions_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `company_transactions_participant_id_foreign` FOREIGN KEY (`participant_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `company_transactions_shareholder_id_foreign` FOREIGN KEY (`shareholder_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `company_transactions_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
