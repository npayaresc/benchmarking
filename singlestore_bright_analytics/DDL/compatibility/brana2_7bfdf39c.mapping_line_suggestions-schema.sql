-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.mapping_line_suggestions-schema.sql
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
CREATE TABLE `mapping_line_suggestions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `mapping_id` bigint unsigned NOT NULL,
  `mapping_line_id` bigint unsigned NOT NULL,
  `structure_line_id` bigint unsigned NOT NULL,
  `probability` double(10,8) unsigned NOT NULL,
  `original_ai_probability` decimal(10,8) unsigned NOT NULL DEFAULT '0.00000000',
  `original_mapping_line_id` bigint unsigned DEFAULT NULL,
  `source` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ai',
  `meta` json DEFAULT NULL,
  `is_refresh_needed` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `mapping_line_ai_suggestions_structure_line_id_foreign` (`structure_line_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=434305 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
