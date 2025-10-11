-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.mapping_rules-schema.sql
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
CREATE TABLE `mapping_rules` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `mapping_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `mapping_rules_created_by_foreign` (`created_by`),
  KEY `mapping_rules_updated_by_foreign` (`updated_by`),
  KEY `mapping_rules_mapping_id_foreign` (`mapping_id`),
  KEY `mapping_rules_dossier_id_foreign` (`dossier_id`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=8 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
