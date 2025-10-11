-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.thread_model_filters-schema.sql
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
CREATE TABLE `thread_model_filters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `model_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'App\\Models\\ThreadComment',
  `model_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `table_column_id` bigint unsigned NOT NULL,
  `data_limitation_id` bigint unsigned DEFAULT NULL,
  `value` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `label` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cell_comment_filters_created_by_foreign` (`created_by`),
  KEY `cell_comment_filters_updated_by_foreign` (`updated_by`),
  KEY `cell_comment_filters_cell_comment_id_foreign` (`model_id`),
  KEY `cell_comment_filters_data_set_id_foreign` (`data_set_id`),
  KEY `cell_comment_filters_table_column_id_foreign` (`table_column_id`),
  KEY `thread_comment_filters_data_limitation_id_foreign` (`data_limitation_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=30 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
