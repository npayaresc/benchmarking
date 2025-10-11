-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.w_conso_ic_partners-schema.sql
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
CREATE TABLE `w_conso_ic_partners` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `app_id` bigint unsigned NOT NULL,
  `conso_group_id` bigint unsigned NOT NULL,
  `lowest_conso_group_id` bigint unsigned NOT NULL,
  `conso_period_id` bigint unsigned NOT NULL,
  `company_id` bigint unsigned NOT NULL,
  `partner_id` bigint unsigned NOT NULL,
  `company_conso_method` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `partner_conso_method` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `company_ic_elimination_percentage` decimal(20,4) NOT NULL,
  `partner_ic_elimination_percentage` decimal(20,4) NOT NULL,
  `lowest_ic_elimination_percentage` decimal(20,4) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`company_id`, `id`)
  KEY `company_id_partner_id` (`company_id`,`partner_id`),
  KEY `conso_group_id` (`conso_group_id`),
  SHARD KEY (`company_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=120133 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
