-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.geolocations-schema.sql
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
CREATE TABLE `geolocations` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `position` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `country_code` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `postal_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `city` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `source` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`)
  KEY `geolocations_created_by_foreign` (`created_by`),
  KEY `geolocations_updated_by_foreign` (`updated_by`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=1596 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
