-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.cash_lines-schema.sql
-- Migrated from MySQL to SingleStore
-- Generated: 2025-10-11 11:26:13
--
-- Migration Notes:
--   - Foreign keys removed (SingleStore reference-only)
--   - UNIQUE constraints removed (SingleStore limitation)
--   - Storage engine optimized based on usage pattern
--   - Shard keys added for distributed performance
--   - PRIMARY KEY/SHARD KEY validated and fixed
--   - Original MySQL partitioning converted to shard keys
--   - Redundant indexes removed

SET NAMES binary;
SET FOREIGN_KEY_CHECKS=0;

SET TIME_ZONE='+00:00' ;
CREATE TABLE `cash_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `account_group_id` bigint unsigned DEFAULT NULL,
  `cash_layer_id` bigint unsigned DEFAULT NULL,
  `cash_planning_id` bigint unsigned DEFAULT NULL,
  `cash_type_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `payment_term_id` bigint unsigned DEFAULT NULL,
  `account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `document_nr` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `document_date` date NOT NULL,
  `due_date` date DEFAULT NULL,
  `projected_payment_date` date NOT NULL,
  `currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `value` decimal(20,4) NOT NULL,
  `source` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `payment_term_description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_factoring` tinyint(1) NOT NULL DEFAULT '0',
  `is_aging_line_outdated` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `cash_lines_account_group_id_foreign` (`account_group_id`),
  KEY `cash_lines_cash_layer_id_foreign` (`cash_layer_id`),
  KEY `cash_lines_cash_planning_id_foreign` (`cash_planning_id`),
  KEY `cash_lines_cash_type_id_foreign` (`cash_type_id`),
  KEY `cash_lines_payment_term_id_foreign` (`payment_term_id`),
  KEY `dossier_id_account_extref` (`dossier_id`,`account_extref`),
  KEY `cash_lines_data_source_id_foreign` (`data_source_id`),
    SORT KEY (`document_date`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=1993394 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
