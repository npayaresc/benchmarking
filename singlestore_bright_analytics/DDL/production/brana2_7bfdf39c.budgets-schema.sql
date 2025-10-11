-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.budgets-schema.sql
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
CREATE TABLE `budgets` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned DEFAULT NULL,
  `book_year_id` bigint unsigned DEFAULT NULL,
  `structure_id` bigint unsigned NOT NULL,
  `budget_type_id` bigint unsigned NOT NULL,
  `budget_status_id` bigint unsigned NOT NULL,
  `x_budget_cluster_id` bigint unsigned NOT NULL,
  `is_imported` tinyint(1) NOT NULL DEFAULT '0',
  `is_locked` tinyint(1) NOT NULL DEFAULT '0',
  `year` int NOT NULL DEFAULT '2000',
  `currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EUR',
  `version` smallint NOT NULL DEFAULT '1',
  `info` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `lock_updated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `lock_updated_by` int unsigned DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `budgets_created_by_foreign` (`created_by`),
  KEY `budgets_updated_by_foreign` (`updated_by`),
  KEY `budgets_structure_id_foreign` (`structure_id`),
  KEY `budgets_budget_type_id_foreign` (`budget_type_id`),
  KEY `budgets_budget_status_id_foreign` (`budget_status_id`),
  KEY `budgets_data_source_id_foreign` (`data_source_id`),
  KEY `budgets_book_year_id_foreign` (`book_year_id`),
  KEY `status_filter` (`dossier_id`,`structure_id`,`budget_type_id`,`budget_status_id`,`x_budget_cluster_id`,`year`),
  KEY `budgets_lock_updated_by_foreign` (`lock_updated_by`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=140 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
