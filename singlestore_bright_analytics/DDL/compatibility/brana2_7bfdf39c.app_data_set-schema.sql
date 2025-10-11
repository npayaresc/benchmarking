-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.app_data_set-schema.sql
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
CREATE TABLE `app_data_set` (
  `app_id` bigint unsigned NOT NULL,
  `data_set_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`app_id`, `data_set_id`),
  KEY `app_data_set_data_set_id_foreign` (`data_set_id`),
  SHARD KEY (`app_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
