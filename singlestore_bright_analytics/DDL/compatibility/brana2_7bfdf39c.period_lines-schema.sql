-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.period_lines-schema.sql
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
CREATE TABLE `period_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `period_id` bigint unsigned NOT NULL,
  `fact_data_set_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned DEFAULT NULL,
  `table_column_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `period_lines_created_by_foreign` (`created_by`),
  KEY `period_lines_updated_by_foreign` (`updated_by`),
  KEY `period_lines_fact_data_set_id_foreign` (`fact_data_set_id`),
  KEY `period_lines_data_set_id_foreign` (`data_set_id`),
  KEY `period_lines_table_column_id_foreign` (`table_column_id`),
  SORT KEY (`id`, `created_at`)

,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE /* AUTO_INCREMENT=28 - SingleStore handles this in distributed mode */ COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
