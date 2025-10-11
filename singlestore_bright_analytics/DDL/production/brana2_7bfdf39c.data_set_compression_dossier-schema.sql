-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.data_set_compression_dossier-schema.sql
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
CREATE TABLE `data_set_compression_dossier` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_compression_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `is_full_process_required` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`dossier_id`, `id`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */
)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=1595 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
