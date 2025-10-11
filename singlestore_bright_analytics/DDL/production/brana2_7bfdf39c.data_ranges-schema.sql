-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.data_ranges-schema.sql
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
CREATE TABLE `data_ranges` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `model_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint unsigned NOT NULL,
  `year_offset` smallint NOT NULL DEFAULT '0',
  `period_offset` smallint NOT NULL DEFAULT '0',
  `summation` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `summation_offset` smallint NOT NULL DEFAULT '0',
  `interval` smallint NOT NULL DEFAULT '-12',
  `interval_period` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'month',
  `reset_period` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `period_range_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `use_calendar_range_filter` tinyint(1) NOT NULL DEFAULT '0',
  `has_ignore_row_dimensions` tinyint(1) NOT NULL DEFAULT '0',
  `has_ignore_column_dimensions` tinyint(1) NOT NULL DEFAULT '0',
  `has_ignore_dimension_filters` tinyint(1) NOT NULL DEFAULT '0',
  `has_custom_period_range_type` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`)
  KEY `data_ranges_created_by_foreign` (`created_by`),
  KEY `data_ranges_updated_by_foreign` (`updated_by`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=17360 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
