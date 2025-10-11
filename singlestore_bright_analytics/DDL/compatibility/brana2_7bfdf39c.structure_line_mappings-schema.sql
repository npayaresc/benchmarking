-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.structure_line_mappings-schema.sql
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
CREATE TABLE `structure_line_mappings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `parent_structure_line_id` bigint unsigned NOT NULL,
  `structure_line_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `structure_line_mappings_parent_structure_line_id_foreign` (`parent_structure_line_id`),
  KEY `structure_line_mappings_structure_line_id_foreign` (`structure_line_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=79 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
