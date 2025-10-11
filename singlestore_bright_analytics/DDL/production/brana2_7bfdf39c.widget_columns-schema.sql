-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.widget_columns-schema.sql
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
CREATE TABLE `widget_columns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `widget_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned DEFAULT NULL,
  `table_column_id` bigint unsigned DEFAULT NULL,
  `structure_level_id` bigint unsigned DEFAULT NULL,
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_dir` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `aggregate` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `source` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'table_column',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `widget_columns_created_by_foreign` (`created_by`),
  KEY `widget_columns_updated_by_foreign` (`updated_by`),
  KEY `widget_columns_widget_id_foreign` (`widget_id`),
  KEY `widget_columns_data_set_id_foreign` (`data_set_id`),
  KEY `widget_columns_table_column_id_foreign` (`table_column_id`),
  KEY `widget_columns_structure_level_id_foreign` (`structure_level_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=453 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
