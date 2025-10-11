-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.company_acquisitions-schema.sql
-- Migrated from MySQL to SingleStore
-- Generated: 2025-10-11 11:26:13
--
-- Migration Notes:
--   - Foreign keys removed (SingleStore reference-only)
--   - UNIQUE constraints removed (SingleStore limitation)
--   - Storage engine optimized based on usage pattern
--   - Shard keys added for distributed performance
--   - PRIMARY KEY/SHARD KEY validated and fixed
--   - Original MySQL partitioning converted to shard keys
--   - Redundant indexes removed

SET NAMES binary;
SET FOREIGN_KEY_CHECKS=0;

SET TIME_ZONE='+00:00' ;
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
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
