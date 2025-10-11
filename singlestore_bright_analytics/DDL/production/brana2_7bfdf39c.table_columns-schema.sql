-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.table_columns-schema.sql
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
CREATE TABLE `table_columns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `table_id` bigint unsigned NOT NULL,
  `fact_data_set_id` bigint unsigned DEFAULT NULL COMMENT 'If this is filled in, the table column is a calculated field.',
  `data_type_id` bigint unsigned NOT NULL,
  `group_by_table_column_id` bigint unsigned DEFAULT NULL,
  `attribute_dimension_id` bigint unsigned DEFAULT NULL,
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `field` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `v1_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `label` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '' COMMENT 'Used in the widget table header',
  `width` smallint unsigned NOT NULL DEFAULT '0' COMMENT 'Used in the widget table header',
  `comment` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `default_value` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT '',
  `input_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_dimension` tinyint(1) NOT NULL DEFAULT '0',
  `is_attribute` tinyint(1) NOT NULL DEFAULT '0',
  `is_currency` tinyint(1) NOT NULL DEFAULT '0',
  `is_generated` tinyint(1) NOT NULL DEFAULT '0',
  `is_hidden` tinyint(1) NOT NULL DEFAULT '0',
  `is_sync_date` tinyint(1) NOT NULL DEFAULT '0',
  `data_length` tinyint unsigned DEFAULT NULL,
  `decimals` tinyint unsigned DEFAULT NULL,
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `cluster_sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`)
  KEY `table_columns_created_by_foreign` (`created_by`),
  KEY `table_columns_updated_by_foreign` (`updated_by`),
  KEY `table_columns_data_type_id_foreign` (`data_type_id`),
  KEY `table_columns_group_by_table_column_id_foreign` (`group_by_table_column_id`),
  KEY `table_columns_attribute_dimension_id_foreign` (`attribute_dimension_id`),
  KEY `table_columns_fact_data_set_id_foreign` (`fact_data_set_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=713 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
