-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.calendar_period_groupings-schema.sql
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
CREATE TABLE `calendar_period_groupings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `calendar_id` bigint unsigned NOT NULL,
  `table_column_id` bigint unsigned NOT NULL,
  `label` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `interval` int unsigned NOT NULL DEFAULT '1',
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `calendar_period_groupings_created_by_foreign` (`created_by`),
  KEY `calendar_period_groupings_updated_by_foreign` (`updated_by`),
  KEY `calendar_period_groupings_calendar_id_foreign` (`calendar_id`),
  KEY `calendar_period_groupings_table_column_id_foreign` (`table_column_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=64 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
