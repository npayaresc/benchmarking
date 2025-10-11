-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.company_transactions-schema.sql
-- Migrated from MySQL to SingleStore
--
-- Notes:
--   - Foreign keys are reference-only (not enforced)
--   - Storage engine chosen based on table usage pattern
--   - Shard keys added for distributed performance
--   - Original partitioning converted to shard keys

SET NAMES binary;
SET FOREIGN_KEY_CHECKS=0;

SET TIME_ZONE='+00:00' ;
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
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `company_transactions_created_by_foreign` (`created_by`),
  KEY `company_transactions_updated_by_foreign` (`updated_by`),
  KEY `company_transactions_company_id_foreign` (`company_id`),
  KEY `company_transactions_shareholder_id_foreign` (`shareholder_id`),
  KEY `company_transactions_participant_id_foreign` (`participant_id`),
  KEY `company_transactions_dossier_id_foreign` (`dossier_id`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
