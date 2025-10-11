-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.ratios-schema.sql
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
CREATE TABLE `ratios` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `metric_group_id` bigint unsigned DEFAULT NULL,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `structure_type` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `format` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'amount',
  `decimals` tinyint unsigned NOT NULL DEFAULT '0',
  `currency_rate_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_average_currency_rate_used` tinyint(1) NOT NULL DEFAULT '0',
  `is_ad_hoc` tinyint unsigned NOT NULL DEFAULT '0',
  `is_formatting_inherited` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Ad hoc ratios can inherit their formatting from the 1st measure/ratio.',
  `is_summation_allowed` tinyint(1) NOT NULL DEFAULT '0',
  `is_protected` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ratios_created_by_foreign` (`created_by`),
  KEY `ratios_updated_by_foreign` (`updated_by`),
  KEY `ratios_metric_group_id_foreign` (`metric_group_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=5603 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
