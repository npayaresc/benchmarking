-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.gl_accounts-schema.sql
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
CREATE TABLE `gl_accounts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `default_gl_account_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned DEFAULT NULL,
  `gl_account_template_line_id` bigint unsigned DEFAULT NULL,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `code_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `statement` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'income',
  `imported_statement` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `general_description` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_ic_excluded` tinyint(1) NOT NULL DEFAULT '0',
  `is_historical_currency_rate` tinyint(1) NOT NULL DEFAULT '0',
  `is_template_overwritten` tinyint(1) NOT NULL DEFAULT '0',
  `is_code_overwritten` tinyint(1) NOT NULL DEFAULT '0',
  `is_name_overwritten` tinyint(1) NOT NULL DEFAULT '0',
  `is_statement_overwritten` tinyint(1) NOT NULL DEFAULT '0',
  `is_general_description_required` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`)
  KEY `gl_accounts_created_by_foreign` (`created_by`),
  KEY `gl_accounts_updated_by_foreign` (`updated_by`),
  KEY `gl_accounts_data_source_id_foreign` (`data_source_id`),
  KEY `gl_accounts_structure_line_id_foreign` (`structure_line_id`),
  KEY `code_name` (`code_name`),
  KEY `code` (`code`),
  KEY `gl_accounts_default_gl_account_id_foreign` (`default_gl_account_id`),
  KEY `gl_accounts_gl_account_template_line_id_foreign` (`gl_account_template_line_id`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=968114 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
