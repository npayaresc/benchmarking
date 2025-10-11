-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.dossier_health_check-schema.sql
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
CREATE TABLE `dossier_health_check` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `health_check_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `dossier_health_check_dossier_id_foreign` (`dossier_id`),
  KEY `dossier_health_check_health_check_id_foreign` (`health_check_id`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
