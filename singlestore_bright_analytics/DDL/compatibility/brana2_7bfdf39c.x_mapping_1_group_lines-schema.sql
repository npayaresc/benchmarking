-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.x_mapping_1_group_lines-schema.sql
-- Migrated from MySQL to SingleStore
--
-- Notes:
--   - Foreign keys are reference-only (not enforced)
--   - Storage engine chosen based on table usage pattern
--   - Shard keys added for distributed performance
--   - Original partitioning converted to shard keys

SET NAMES binary;
SET FOREIGN_KEY_CHECKS=0;

SET TIME_ZONE='+00:00' ;
CREATE TABLE `x_mapping_1_group_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all columns',
  `mapping_rule_id` bigint unsigned DEFAULT NULL,
  `mapping_group_id` bigint unsigned DEFAULT NULL,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `is_ignored` tinyint(1) NOT NULL DEFAULT '0',
  `is_invalid` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'GL account statement is no longer valid, will be skipped.',
  `count` int unsigned NOT NULL DEFAULT '0',
  `total` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `dimension_4` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimension_label_6` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimension_label_7` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `x_mapping_1_group_lines_mapping_group_id_foreign` (`mapping_group_id`),
  KEY `index_dimensions` (`dimension_4`),
  SORT KEY (`id`)

,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE /* AUTO_INCREMENT=226896 - SingleStore handles this in distributed mode */ COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
