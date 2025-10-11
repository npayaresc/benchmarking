-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.cash_plannings-schema.sql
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
CREATE TABLE `cash_plannings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `budget_scenario_id` bigint unsigned DEFAULT NULL,
  `budget_status_id` bigint unsigned DEFAULT NULL,
  `cash_layer_id` bigint unsigned NOT NULL,
  `cash_type_id` bigint unsigned NOT NULL,
  `structure_id` bigint unsigned DEFAULT NULL,
  `extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `nr` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `document_date` date NOT NULL,
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `input_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'value',
  `value` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `multiplier` decimal(20,4) NOT NULL DEFAULT '1.0000',
  `budget_period` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'end_of_month',
  `budget_period_day` smallint unsigned NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cash_plannings_budget_scenario_id_foreign` (`budget_scenario_id`),
  KEY `cash_plannings_budget_status_id_foreign` (`budget_status_id`),
  KEY `cash_plannings_cash_layer_id_foreign` (`cash_layer_id`),
  KEY `cash_plannings_cash_type_id_foreign` (`cash_type_id`),
  KEY `cash_plannings_structure_id_foreign` (`structure_id`),
  KEY `cash_plannings_created_by_foreign` (`created_by`),
  KEY `cash_plannings_updated_by_foreign` (`updated_by`),
  KEY `cash_plannings_data_source_id_foreign` (`data_source_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
