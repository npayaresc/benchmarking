-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.health_check_results-schema.sql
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
CREATE TABLE `health_check_results` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `health_check_id` bigint unsigned NOT NULL,
  `health_check_batch_id` bigint unsigned NOT NULL,
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `health_check_results_health_check_id_foreign` (`health_check_id`),
  KEY `health_check_results_health_check_batch_id_foreign` (`health_check_batch_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=23542 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
