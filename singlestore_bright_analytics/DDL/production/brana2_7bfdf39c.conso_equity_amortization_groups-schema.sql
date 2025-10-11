-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.conso_equity_amortization_groups-schema.sql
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
CREATE TABLE `conso_equity_amortization_groups` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `conso_equity_id` bigint unsigned NOT NULL,
  `ref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `pl_gl_account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `bs_gl_account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `has_amortization` tinyint(1) NOT NULL DEFAULT '0',
  `has_deferred_tax_rate` tinyint(1) NOT NULL DEFAULT '0',
  `deferred_tax_rate` decimal(20,4) DEFAULT '0.0000',
  `periodicity_interval` smallint unsigned NOT NULL DEFAULT '1',
  `periodicity_start_date` date DEFAULT NULL,
  `periodicity_end_date` date DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `conso_equity_amortization_groups_created_by_foreign` (`created_by`),
  KEY `conso_equity_amortization_groups_updated_by_foreign` (`updated_by`),
  KEY `conso_equity_amortization_groups_conso_equity_id_foreign` (`conso_equity_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
