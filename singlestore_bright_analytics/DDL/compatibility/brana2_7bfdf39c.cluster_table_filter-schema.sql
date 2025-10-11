-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.cluster_table_filter-schema.sql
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
CREATE TABLE `cluster_table_filter` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cluster_table_id` bigint unsigned NOT NULL,
  `filter_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cluster_table_filter_cluster_table_id_foreign` (`cluster_table_id`),
  KEY `cluster_table_filter_filter_id_foreign` (`filter_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=45 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
