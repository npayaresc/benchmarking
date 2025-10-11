-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.data_set_compression_clusters-schema.sql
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
CREATE TABLE `data_set_compression_clusters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_compression_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  `table_compression_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `data_set_compression_clusters_data_set_compression_id_foreign` (`data_set_compression_id`),
  KEY `data_set_compression_clusters_data_set_id_foreign` (`data_set_id`),
  KEY `data_set_compression_clusters_table_compression_id_foreign` (`table_compression_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=362 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
