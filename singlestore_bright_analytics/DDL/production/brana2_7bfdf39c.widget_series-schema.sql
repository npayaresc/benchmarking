-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.widget_series-schema.sql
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
CREATE TABLE `widget_series` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `widget_serie_group_id` bigint unsigned NOT NULL,
  `ratio_id` bigint unsigned DEFAULT NULL,
  `compare_ratio_id` bigint unsigned DEFAULT NULL,
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `compare_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `chart_type` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'line',
  `ignore_segment_by` tinyint(1) NOT NULL DEFAULT '0',
  `theme` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'brightanalytics',
  `color` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `color_source` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'auto' COMMENT 'This is used to determine if the color was auto-generated or manually selected',
  `style` json NOT NULL,
  `header_style` json NOT NULL,
  `has_data_label` tinyint(1) NOT NULL DEFAULT '0',
  `is_opposite_axis` tinyint(1) NOT NULL DEFAULT '0',
  `is_running_total_dimension` tinyint(1) NOT NULL DEFAULT '0',
  `is_subtotal` tinyint(1) NOT NULL DEFAULT '0',
  `has_condition_gradient` tinyint(1) NOT NULL DEFAULT '0',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `widget_series_created_by_foreign` (`created_by`),
  KEY `widget_series_updated_by_foreign` (`updated_by`),
  KEY `widget_series_widget_serie_group_id_foreign` (`widget_serie_group_id`),
  KEY `widget_series_ratio_id_foreign` (`ratio_id`),
  KEY `widget_series_compare_ratio_id_foreign` (`compare_ratio_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=5330 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
