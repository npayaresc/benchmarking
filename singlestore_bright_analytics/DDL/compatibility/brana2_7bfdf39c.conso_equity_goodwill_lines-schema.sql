-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.conso_equity_goodwill_lines-schema.sql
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
CREATE TABLE `conso_equity_goodwill_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `conso_equity_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `parent_dossier_id` bigint unsigned NOT NULL,
  `gl_account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `doc_debit` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `doc_credit` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `conso_equity_goodwill_lines_conso_equity_id_foreign` (`conso_equity_id`),
  KEY `conso_equity_goodwill_lines_dossier_id_foreign` (`dossier_id`),
  KEY `conso_equity_goodwill_lines_parent_dossier_id_foreign` (`parent_dossier_id`),
  SORT KEY (`dossier_id`, `created_at`)

,
  SHARD KEY (`dossier_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
