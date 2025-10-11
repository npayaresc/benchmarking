-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.external_saldos-schema.sql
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
CREATE TABLE `external_saldos` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `calperiod` int NOT NULL,
  `gl_account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount_neg` decimal(20,4) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `external_saldos_data_source_id_foreign` (`data_source_id`),
  KEY `external_saldos_dossier_id_index` (`dossier_id`),
  KEY `external_saldos_calperiod_index` (`calperiod`),
  KEY `external_saldos_gl_account_extref_index` (`gl_account_extref`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
