-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.filter_lines-schema.sql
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
CREATE TABLE `filter_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `filter_id` bigint unsigned NOT NULL,
  `left_data_set_id` bigint unsigned NOT NULL,
  `left_table_column_id` bigint unsigned NOT NULL,
  `right_data_set_id` bigint unsigned DEFAULT NULL,
  `right_table_column_id` bigint unsigned DEFAULT NULL,
  `action` varchar(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'and',
  `operator` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'equal_to',
  `right_value` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `right_value_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'value',
  `left_parentheses` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `right_parentheses` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `filter_lines_filter_id_foreign` (`filter_id`),
  KEY `filter_lines_left_table_column_id_foreign` (`left_table_column_id`),
  KEY `filter_lines_right_table_column_id_foreign` (`right_table_column_id`),
  KEY `filter_lines_left_data_set_id_foreign` (`left_data_set_id`),
  KEY `filter_lines_right_data_set_id_foreign` (`right_data_set_id`),
    SORT KEY (`id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=174 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
