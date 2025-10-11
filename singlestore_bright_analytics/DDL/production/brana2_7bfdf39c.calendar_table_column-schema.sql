-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.calendar_table_column-schema.sql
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
CREATE TABLE `calendar_table_column` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `table_column_id` bigint unsigned NOT NULL,
  `calendar_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `calendar_table_column_table_column_id_foreign` (`table_column_id`),
  KEY `calendar_table_column_calendar_id_foreign` (`calendar_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
