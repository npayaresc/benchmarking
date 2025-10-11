-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.comment_data_set_columns-schema.sql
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
CREATE TABLE `comment_data_set_columns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `comment_data_set_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `table_column_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `comment_data_set_columns_comment_data_set_id_foreign` (`comment_data_set_id`),
  KEY `comment_data_set_columns_data_set_id_foreign` (`data_set_id`),
  KEY `comment_data_set_columns_table_column_id_foreign` (`table_column_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=3 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
