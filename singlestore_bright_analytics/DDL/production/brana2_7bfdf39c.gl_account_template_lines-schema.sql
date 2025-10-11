-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.gl_account_template_lines-schema.sql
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
CREATE TABLE `gl_account_template_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `gl_account_template_id` bigint unsigned NOT NULL,
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'equals_to',
  `value1` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `value2` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_ic_excluded` tinyint(1) NOT NULL DEFAULT '0',
  `is_historical_currency_rate` tinyint(1) NOT NULL DEFAULT '0',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `gl_account_template_lines_gl_account_template_id_foreign` (`gl_account_template_id`),
    SORT KEY (`id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
