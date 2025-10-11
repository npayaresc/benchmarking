-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.mapping_template_lines-schema.sql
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
CREATE TABLE `mapping_template_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `mapping_template_id` bigint unsigned DEFAULT NULL,
  `dimension_label_id` bigint unsigned NOT NULL,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `operator` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'equals_to',
  `value1` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `value2` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_ignored` tinyint(1) NOT NULL DEFAULT '0',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `mapping_template_lines_mapping_template_id_foreign` (`mapping_template_id`),
  KEY `mapping_template_lines_dimension_label_id_foreign` (`dimension_label_id`),
  KEY `mapping_template_lines_structure_line_id_foreign` (`structure_line_id`),
  SORT KEY (`id`)

,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE /* AUTO_INCREMENT=121 - SingleStore handles this in distributed mode */ COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
