-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.data_set_related_data_set-schema.sql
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
CREATE TABLE `data_set_related_data_set` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_id` bigint unsigned NOT NULL,
  `related_data_set_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `data_set_related_data_set_data_set_id_foreign` (`data_set_id`),
  KEY `data_set_related_data_set_related_data_set_id_foreign` (`related_data_set_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=238 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
