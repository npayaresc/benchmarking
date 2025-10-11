-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.comment_data_set_columns-schema.sql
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
CREATE TABLE `comment_data_set_columns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `comment_data_set_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `table_column_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `comment_data_set_columns_comment_data_set_id_foreign` (`comment_data_set_id`),
  KEY `comment_data_set_columns_data_set_id_foreign` (`data_set_id`),
  KEY `comment_data_set_columns_table_column_id_foreign` (`table_column_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
