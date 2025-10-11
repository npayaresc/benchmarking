-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.measures-schema.sql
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
CREATE TABLE `measures` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `metric_group_id` bigint unsigned NOT NULL DEFAULT '1',
  `data_set_id` bigint unsigned NOT NULL,
  `fact_data_set_id` bigint unsigned NOT NULL,
  `date_data_set_id` bigint unsigned DEFAULT NULL,
  `date_table_column_id` bigint unsigned DEFAULT NULL,
  `recurring_data_set_id` bigint unsigned DEFAULT NULL,
  `recurring_table_column_id` bigint unsigned DEFAULT NULL,
  `drill_down_widget_id` bigint unsigned DEFAULT NULL,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `v1_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'total',
  `structure_type` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_liabilities_inverted` tinyint(1) NOT NULL DEFAULT '0',
  `is_protected` tinyint(1) NOT NULL DEFAULT '0',
  `format` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'amount',
  `decimals` tinyint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `measures_created_by_foreign` (`created_by`),
  KEY `measures_updated_by_foreign` (`updated_by`),
  KEY `measures_data_set_id_foreign` (`data_set_id`),
  KEY `measures_date_data_set_id_foreign` (`date_data_set_id`),
  KEY `measures_date_table_column_id_foreign` (`date_table_column_id`),
  KEY `measures_recurring_data_set_id_foreign` (`recurring_data_set_id`),
  KEY `measures_recurring_table_column_id_foreign` (`recurring_table_column_id`),
  KEY `measures_drill_down_widget_id_foreign` (`drill_down_widget_id`),
  KEY `measures_fact_data_set_id_foreign` (`fact_data_set_id`),
  KEY `measures_metric_group_id_foreign` (`metric_group_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=172 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
