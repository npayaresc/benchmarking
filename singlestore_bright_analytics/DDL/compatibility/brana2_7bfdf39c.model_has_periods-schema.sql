-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.model_has_periods-schema.sql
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
CREATE TABLE `model_has_periods` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `period_id` bigint unsigned NOT NULL,
  `model_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint unsigned NOT NULL,
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `model_has_periods_created_by_foreign` (`created_by`),
  KEY `model_has_periods_updated_by_foreign` (`updated_by`),
  KEY `model_has_periods_period_id_foreign` (`period_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=5 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
