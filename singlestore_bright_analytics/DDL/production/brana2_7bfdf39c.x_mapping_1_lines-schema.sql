-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.x_mapping_1_lines-schema.sql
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
CREATE TABLE `x_mapping_1_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all columns',
  `mapping_rule_id` bigint unsigned DEFAULT NULL,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `mapping_template_line_id` bigint unsigned DEFAULT NULL COMMENT 'The mapping template line that was used to automatically map this line.',
  `x_mapping_group_id` bigint unsigned DEFAULT NULL,
  `action` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_ignored` tinyint(1) NOT NULL DEFAULT '0',
  `is_overwritten` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Is mapped via detail, ignored when mapping via groups',
  `is_retained` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Will not be cleared even if unmapped.',
  `is_invalid` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'GL account statement is no longer valid, will be skipped.',
  `total` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `dimension_2` bigint unsigned DEFAULT NULL COMMENT 'Auto Increment',
  `dimension_label_3` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimension_label_4` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimension_4` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimension_label_6` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimension_label_7` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
  KEY `index_dimensions` (`dimension_2`,`dimension_4`),
    SORT KEY (`id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=247800 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
