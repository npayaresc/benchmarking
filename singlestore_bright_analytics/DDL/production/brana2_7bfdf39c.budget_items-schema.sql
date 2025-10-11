-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.budget_items-schema.sql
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
CREATE TABLE `budget_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dossier_id` bigint unsigned DEFAULT NULL,
  `budget_id` bigint unsigned NOT NULL,
  `budget_layer_id` bigint unsigned NOT NULL,
  `compare_budget_layer_id` bigint unsigned DEFAULT NULL,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `mapping_line_id` bigint unsigned DEFAULT NULL,
  `gl_account_id` bigint unsigned DEFAULT NULL,
  `calculated_structure_line_id` bigint unsigned DEFAULT NULL,
  `formula_structure_line_id` bigint unsigned DEFAULT NULL,
  `formula_budget_item_id` bigint unsigned DEFAULT NULL,
  `input_table_1_id` bigint unsigned DEFAULT NULL,
  `input_table_2_id` bigint unsigned DEFAULT NULL,
  `input_table_3_id` bigint unsigned DEFAULT NULL,
  `account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `formula` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `info` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `is_include_underlying_dimensions` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `budget_items_created_by_foreign` (`created_by`),
  KEY `budget_items_updated_by_foreign` (`updated_by`),
  KEY `budget_items_budget_id_foreign` (`budget_id`),
  KEY `budget_items_budget_layer_id_foreign` (`budget_layer_id`),
  KEY `budget_items_structure_line_id_foreign` (`structure_line_id`),
  KEY `budget_items_gl_account_id_foreign` (`gl_account_id`),
  KEY `budget_items_calculated_structure_line_id_foreign` (`calculated_structure_line_id`),
  KEY `budget_items_compare_budget_layer_id_foreign` (`compare_budget_layer_id`),
  KEY `budget_items_formula_structure_line_id_foreign` (`formula_structure_line_id`),
  KEY `budget_items_formula_budget_item_id_foreign` (`formula_budget_item_id`),
  KEY `budget_items_input_table_1_id_foreign` (`input_table_1_id`),
  KEY `budget_items_input_table_2_id_foreign` (`input_table_2_id`),
  KEY `budget_items_input_table_3_id_foreign` (`input_table_3_id`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=5786 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
