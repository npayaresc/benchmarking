-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.admin_limitation_dossier-schema.sql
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
CREATE TABLE `admin_limitation_dossier` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `admin_limitation_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `admin_limitation_dossier_created_by_foreign` (`created_by`),
  KEY `admin_limitation_dossier_updated_by_foreign` (`updated_by`),
  KEY `admin_limitation_dossier_dossier_id_foreign` (`dossier_id`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=4 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
