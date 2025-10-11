-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.matching_groups-schema.sql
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
CREATE TABLE `matching_groups` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `leading_matching_group_id` bigint unsigned DEFAULT NULL,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `currency_margin` decimal(20,4) NOT NULL DEFAULT '0.1500',
  `confidence_margin` decimal(20,4) NOT NULL DEFAULT '0.2000',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `matching_groups_created_by_foreign` (`created_by`),
  KEY `matching_groups_updated_by_foreign` (`updated_by`),
  KEY `matching_groups_leading_matching_group_id_foreign` (`leading_matching_group_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
