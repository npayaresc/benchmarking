-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.mappings-schema.sql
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
CREATE TABLE `mappings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `fact_data_set_id` bigint unsigned NOT NULL,
  `structure_id` bigint unsigned NOT NULL,
  `is_excluded_dossiers` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `mappings_fact_data_set_id_foreign` (`fact_data_set_id`),
  KEY `mappings_structure_id_foreign` (`structure_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=6 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
