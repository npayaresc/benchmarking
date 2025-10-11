-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.postings_tc1-schema.sql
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
CREATE TABLE `postings_tc1` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all columns',
  `dossier_id` bigint unsigned DEFAULT '0',
  `app_id` bigint unsigned DEFAULT NULL,
  `conso_group_id` bigint unsigned DEFAULT NULL,
  `original_conso_group_id` bigint unsigned DEFAULT NULL,
  `conso_period_id` bigint unsigned DEFAULT NULL,
  `original_journal_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'accounting',
  `conso_journal_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `cta_extref` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_ic_elimination` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`dossier_id`, `id`)  KEY `index_table_column_98` (`app_id`),
  KEY `index_table_column_99` (`conso_group_id`),
  KEY `index_table_column_650` (`original_conso_group_id`),
  KEY `index_table_column_100` (`conso_period_id`),
  KEY `index_table_column_239` (`original_journal_extref`),
  KEY `index_table_column_263` (`conso_journal_extref`),
  KEY `index_table_column_186` (`cta_extref`),
  KEY `index_table_column_187` (`is_ic_elimination`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=7611 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
