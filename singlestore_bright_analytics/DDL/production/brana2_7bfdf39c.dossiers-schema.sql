-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.dossiers-schema.sql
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
CREATE TABLE `dossiers` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned DEFAULT NULL,
  `conso_group_id` bigint unsigned DEFAULT NULL,
  `parent_dossier_id` bigint unsigned DEFAULT NULL,
  `book_year_dossier_id` bigint unsigned DEFAULT NULL,
  `mapping_dossier_id` bigint unsigned DEFAULT NULL,
  `migration_dossier_id` bigint unsigned DEFAULT NULL,
  `gl_account_template_id` bigint unsigned DEFAULT NULL,
  `brightsync_dossier_extref` bigint unsigned DEFAULT NULL,
  `connection_extref` bigint unsigned DEFAULT NULL,
  `connection_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `extref` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `legacy_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `original_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `vat_number` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `coa_standard_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `book_year_start_formula` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `book_year_start` int NOT NULL DEFAULT '0',
  `book_year_end` int NOT NULL DEFAULT '0',
  `sync_start_date_formula` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'custom',
  `sync_start_date` date DEFAULT NULL,
  `sync_end_date` date DEFAULT NULL,
  `process_finance_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `finance_periodicity` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'year_month',
  `source` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `mapping_column_name` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'extref',
  `is_full_process_finance_required` tinyint(1) NOT NULL DEFAULT '1',
  `is_shared` tinyint(1) NOT NULL DEFAULT '1',
  `is_archived` tinyint(1) NOT NULL DEFAULT '0',
  `is_financial` tinyint(1) NOT NULL DEFAULT '0',
  `is_operations` tinyint(1) NOT NULL DEFAULT '0',
  `is_internal` tinyint(1) NOT NULL DEFAULT '0',
  `is_overwrite_mappings` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Currently mapped lines will be overwritten by the mapping dossier.',
  `is_data_check_completed` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`)
  KEY `dossiers_created_by_foreign` (`created_by`),
  KEY `dossiers_updated_by_foreign` (`updated_by`),
  KEY `dossiers_company_id_foreign` (`company_id`),
  KEY `dossiers_parent_dossier_id_foreign` (`parent_dossier_id`),
  KEY `dossiers_connections_foreign` (`connection_extref`,`connection_type`),
  KEY `dossiers_conso_group_id_foreign` (`conso_group_id`),
  KEY `company_id` (`company_id`),
  KEY `dossiers_mapping_dossier_id_foreign` (`mapping_dossier_id`),
  KEY `dossiers_book_year_dossier_id_foreign` (`book_year_dossier_id`),
  KEY `dossiers_gl_account_template_id_foreign` (`gl_account_template_id`),
  KEY `dossiers_migration_dossier_id_foreign` (`migration_dossier_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
