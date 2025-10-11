/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `company_acquisitions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `shareholder_id` bigint unsigned DEFAULT NULL,
  `participant_id` bigint unsigned NOT NULL,
  `date` date NOT NULL,
  `type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `other_shareholder_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `financial_rights` int NOT NULL,
  `financial_rights_total` int NOT NULL,
  `financial_rights_percentage` decimal(20,4) NOT NULL,
  `voting_rights` int NOT NULL,
  `voting_rights_total` int NOT NULL,
  `voting_rights_percentage` decimal(20,4) NOT NULL,
  `is_financial_rights_manual` tinyint(1) NOT NULL DEFAULT '0',
  `is_generated` tinyint(1) NOT NULL DEFAULT '0',
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `company_acquisitions_created_by_foreign` (`created_by`),
  KEY `company_acquisitions_updated_by_foreign` (`updated_by`),
  KEY `company_acquisitions_shareholder_id_foreign` (`shareholder_id`),
  KEY `company_acquisitions_participant_id_foreign` (`participant_id`),
  CONSTRAINT `company_acquisitions_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `company_acquisitions_participant_id_foreign` FOREIGN KEY (`participant_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `company_acquisitions_shareholder_id_foreign` FOREIGN KEY (`shareholder_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `company_acquisitions_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
