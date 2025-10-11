-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.dimension_filters-schema.sql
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
CREATE TABLE `dimension_filters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `app_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned DEFAULT NULL,
  `group_by_table_column_id` bigint unsigned DEFAULT NULL,
  `label_by_table_column_id` bigint unsigned DEFAULT NULL,
  `sort_by_table_column_id` bigint unsigned DEFAULT NULL,
  `sort_dir` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'asc',
  `label` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_filter` tinyint(1) NOT NULL DEFAULT '1',
  `is_segment` tinyint(1) NOT NULL DEFAULT '0',
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `v1_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_single_select` tinyint(1) NOT NULL DEFAULT '0',
  `is_empty_hidden` tinyint(1) NOT NULL DEFAULT '0',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`)
  KEY `dimension_filters_created_by_foreign` (`created_by`),
  KEY `dimension_filters_updated_by_foreign` (`updated_by`),
  KEY `dimension_filters_data_set_id_foreign` (`data_set_id`),
  KEY `dimension_filters_group_by_table_column_id_foreign` (`group_by_table_column_id`),
  KEY `dimension_filters_label_by_table_column_id_foreign` (`label_by_table_column_id`),
  KEY `dimension_filters_sort_by_table_column_id_foreign` (`sort_by_table_column_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=207 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
