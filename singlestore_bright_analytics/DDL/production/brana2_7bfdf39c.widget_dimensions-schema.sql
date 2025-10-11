-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.widget_dimensions-schema.sql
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
CREATE TABLE `widget_dimensions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `widget_id` bigint unsigned NOT NULL,
  `widget_serie_id` bigint unsigned DEFAULT NULL,
  `structure_id` bigint unsigned DEFAULT NULL,
  `data_set_id` bigint unsigned DEFAULT NULL,
  `dimension_filter_id` bigint unsigned DEFAULT NULL,
  `group_by_table_column_id` bigint unsigned DEFAULT NULL,
  `label_by_table_column_id` bigint unsigned DEFAULT NULL,
  `sort_by_table_column_id` bigint unsigned DEFAULT NULL,
  `sort_dir` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'asc',
  `sort_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'column',
  `type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'column',
  `source` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'table_column',
  `position` varchar(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'top',
  `is_running_total` tinyint(1) NOT NULL DEFAULT '0',
  `style` json NOT NULL,
  `is_header_style_inherited` tinyint(1) NOT NULL DEFAULT '1',
  `header_style` json NOT NULL,
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `widget_dimensions_created_by_foreign` (`created_by`),
  KEY `widget_dimensions_updated_by_foreign` (`updated_by`),
  KEY `widget_dimensions_widget_id_foreign` (`widget_id`),
  KEY `widget_dimensions_widget_serie_id_foreign` (`widget_serie_id`),
  KEY `widget_dimensions_structure_id_foreign` (`structure_id`),
  KEY `widget_dimensions_data_set_id_foreign` (`data_set_id`),
  KEY `widget_dimensions_group_by_table_column_id_foreign` (`group_by_table_column_id`),
  KEY `widget_dimensions_label_by_table_column_id_foreign` (`label_by_table_column_id`),
  KEY `widget_dimensions_sort_by_table_column_id_foreign` (`sort_by_table_column_id`),
  KEY `widget_dimensions_dimension_filter_id_foreign` (`dimension_filter_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=1647 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
