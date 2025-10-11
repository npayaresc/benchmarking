-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.ratio_lines-schema.sql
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
CREATE TABLE `ratio_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ratio_id` bigint unsigned NOT NULL,
  `measure_id` bigint unsigned DEFAULT NULL,
  `sub_ratio_id` bigint unsigned DEFAULT NULL,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `structure_tag_id` bigint unsigned DEFAULT NULL,
  `action` varchar(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '+',
  `aggregate` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'value',
  `value` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `left_parentheses` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `right_parentheses` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `ratio_lines_ratio_id_foreign` (`ratio_id`),
  KEY `ratio_lines_measure_id_foreign` (`measure_id`),
  KEY `ratio_lines_sub_ratio_id_foreign` (`sub_ratio_id`),
  KEY `ratio_lines_structure_line_id_foreign` (`structure_line_id`),
  KEY `ratio_lines_structure_tag_id_foreign` (`structure_tag_id`),
    SORT KEY (`id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=17947 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
