-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.thread_model_filters-schema.sql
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
CREATE TABLE `thread_model_filters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `model_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'App\\Models\\ThreadComment',
  `model_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `table_column_id` bigint unsigned NOT NULL,
  `data_limitation_id` bigint unsigned DEFAULT NULL,
  `value` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `label` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cell_comment_filters_created_by_foreign` (`created_by`),
  KEY `cell_comment_filters_updated_by_foreign` (`updated_by`),
  KEY `cell_comment_filters_cell_comment_id_foreign` (`model_id`),
  KEY `cell_comment_filters_data_set_id_foreign` (`data_set_id`),
  KEY `cell_comment_filters_table_column_id_foreign` (`table_column_id`),
  KEY `thread_comment_filters_data_limitation_id_foreign` (`data_limitation_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
