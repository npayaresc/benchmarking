-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.table_column_mappings-schema.sql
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
CREATE TABLE `table_column_mappings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `table_column_id` bigint unsigned NOT NULL,
  `data_source_id` bigint unsigned NOT NULL,
  `formula` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `table_column_mappings_created_by_foreign` (`created_by`),
  KEY `table_column_mappings_updated_by_foreign` (`updated_by`),
  KEY `table_column_mappings_data_source_id_foreign` (`data_source_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=555 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
