-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.conso_equity_amortization_group_gl_accounts-schema.sql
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
CREATE TABLE `conso_equity_amortization_group_gl_accounts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `conso_equity_amortization_group_id` bigint unsigned NOT NULL,
  `gl_account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gl_account_dossier_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `amortization_group_id_foreign` (`conso_equity_amortization_group_id`),
  KEY `amortization_group_gl_account_dossier_id_foreign` (`gl_account_dossier_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
