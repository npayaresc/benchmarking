-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.gl_account_ic_gl_account-schema.sql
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
CREATE TABLE `gl_account_ic_gl_account` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `gl_account_id` bigint unsigned NOT NULL,
  `ic_gl_account_dossier_id` bigint unsigned NOT NULL,
  `ic_gl_account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `gl_account_ic_gl_account_gl_account_id_foreign` (`gl_account_id`),
  KEY `gl_account_ic_gl_account_ic_gl_account_dossier_id_foreign` (`ic_gl_account_dossier_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
