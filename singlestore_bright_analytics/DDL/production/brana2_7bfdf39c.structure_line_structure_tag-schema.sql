-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.structure_line_structure_tag-schema.sql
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
CREATE TABLE `structure_line_structure_tag` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `structure_line_id` bigint unsigned NOT NULL,
  `structure_tag_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`)
  KEY `structure_line_structure_tag_created_by_foreign` (`created_by`),
  KEY `structure_line_structure_tag_updated_by_foreign` (`updated_by`),
  KEY `structure_line_structure_tag_structure_line_id_foreign` (`structure_line_id`),
  KEY `structure_line_structure_tag_structure_tag_id_foreign` (`structure_tag_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=51 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
