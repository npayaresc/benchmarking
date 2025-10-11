-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.x_structure_level_25_lines-schema.sql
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
CREATE TABLE `x_structure_level_25_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `parent_id` bigint unsigned DEFAULT NULL,
  `ratio_id` bigint unsigned DEFAULT NULL,
  `name` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sorting` int unsigned DEFAULT NULL,
  `is_extra` tinyint(1) DEFAULT NULL,
  `is_budget` tinyint(1) NOT NULL DEFAULT '0',
  `is_drill_down_restriction_enabled` tinyint(1) NOT NULL DEFAULT '0',
  `is_conso` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `sorting` (`sorting`),
  SORT KEY (`id`)

,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE /* AUTO_INCREMENT=11 - SingleStore handles this in distributed mode */ COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
