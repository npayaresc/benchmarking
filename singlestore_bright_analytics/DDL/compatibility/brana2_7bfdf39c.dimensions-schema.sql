-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.dimensions-schema.sql
-- Migrated from MySQL to SingleStore
--
-- Notes:
--   - Foreign keys are reference-only (not enforced)
--   - Storage engine chosen based on table usage pattern
--   - Shard keys added for distributed performance
--   - Original partitioning converted to shard keys

SET NAMES binary;
SET FOREIGN_KEY_CHECKS=0;

SET TIME_ZONE='+00:00' ;
CREATE TABLE `dimensions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_id` bigint unsigned DEFAULT NULL,
  `group_by_table_column_id` bigint unsigned DEFAULT NULL,
  `sort_by_table_column_id` bigint unsigned DEFAULT NULL,
  `sort_dir` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'asc',
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `has_dossier_dependency` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `dimensions_created_by_foreign` (`created_by`),
  KEY `dimensions_updated_by_foreign` (`updated_by`),
  KEY `dimensions_data_set_id_foreign` (`data_set_id`),
  KEY `dimensions_group_by_table_column_id_foreign` (`group_by_table_column_id`),
  KEY `dimensions_sort_by_table_column_id_foreign` (`sort_by_table_column_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=15 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
