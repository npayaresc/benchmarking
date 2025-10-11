-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.cluster_table_data_set-schema.sql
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
CREATE TABLE `cluster_table_data_set` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cluster_table_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `is_via_date_column` tinyint(1) NOT NULL,
  `is_via_filter` tinyint(1) NOT NULL,
  `is_via_dimension_filter` tinyint(1) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
  KEY `cluster_table_data_set_cluster_table_id_foreign` (`cluster_table_id`),
  KEY `cluster_table_data_set_data_set_id_foreign` (`data_set_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=390883 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
