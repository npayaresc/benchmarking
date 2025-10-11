-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.data_sources-schema.sql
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
CREATE TABLE `data_sources` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `table_id` bigint unsigned DEFAULT NULL,
  `connection_id` bigint unsigned DEFAULT NULL,
  `brightsync_dossier_id` bigint unsigned DEFAULT NULL,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `source_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `load_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `v1_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `decimal_separator` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'dot',
  `has_dossier_filter` tinyint(1) NOT NULL DEFAULT '0',
  `is_excluded_dossiers` tinyint(1) NOT NULL DEFAULT '1',
  `is_excluded_from_data_load` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Indicates if the data source should be included in dataloads',
  `is_include_internal_dossiers_enabled` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Indicates if the data source should also process internal dossiers',
  `is_incremental_enabled` tinyint(1) NOT NULL DEFAULT '0',
  `is_post_import_hook_enabled` tinyint(1) NOT NULL DEFAULT '0',
  `post_import_hook_query` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `records_count` int unsigned NOT NULL DEFAULT '0',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `last_import_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `data_sources_created_by_foreign` (`created_by`),
  KEY `data_sources_updated_by_foreign` (`updated_by`),
  KEY `data_sources_table_id_foreign` (`table_id`),
  KEY `data_sources_connection_id_foreign` (`connection_id`),
  KEY `data_sources_brightsync_dossier_id_foreign` (`brightsync_dossier_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=46 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
