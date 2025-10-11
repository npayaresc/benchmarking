-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.data_load_data_source-schema.sql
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
CREATE TABLE `data_load_data_source` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_load_id` bigint unsigned NOT NULL,
  `data_source_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`)
  KEY `data_load_data_source_data_load_id_foreign` (`data_load_id`),
  KEY `data_load_data_source_data_source_id_foreign` (`data_source_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
