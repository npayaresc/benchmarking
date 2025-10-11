-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.transaction_lines-schema.sql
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
CREATE TABLE `transaction_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `workflow_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `parent_dossier_id` bigint unsigned NOT NULL,
  `original_dossier_id` bigint unsigned DEFAULT NULL,
  `extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `original_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `posting_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `book_year` int NOT NULL DEFAULT '0',
  `entry_nr` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `gl_account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `project_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `employee_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `cost_center_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `cost_unit_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `analytical_1` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `analytical_2` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `analytical_3` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `transaction_type` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `amount` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `amount_neg` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `debit` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `credit` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `doc_debit` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `doc_credit` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`)
  KEY `data_source_id_dossier_id` (`data_source_id`,`dossier_id`),
  KEY `transaction_lines_workflow_id_foreign` (`workflow_id`),
  KEY `transaction_lines_parent_dossier_id_foreign` (`parent_dossier_id`),
  KEY `transaction_lines_original_dossier_id_foreign` (`original_dossier_id`),
  KEY `parent_dossier_id_account_extref` (`parent_dossier_id`,`account_extref`),
  KEY `parent_dossier_id_cc_extref` (`parent_dossier_id`,`cost_center_extref`),
  KEY `parent_dossier_id_cu_extref` (`parent_dossier_id`,`cost_unit_extref`),
  KEY `gl_account_extref` (`gl_account_extref`),
  KEY `dossier_id_posting_extref_amount` (`dossier_id`,`posting_extref`,`amount`),
  KEY `drill_down` (`parent_dossier_id`,`gl_account_extref`,`dossier_id`,`posting_extref`,`account_extref`,`cost_center_extref`,`cost_unit_extref`),
  KEY `parent_dossier_id_project_extref` (`parent_dossier_id`,`project_extref`),
    SORT KEY (`created_at`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=56243471 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
