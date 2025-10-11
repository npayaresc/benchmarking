-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.postings-schema.sql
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
CREATE TABLE `postings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `workflow_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `parent_dossier_id` bigint unsigned NOT NULL,
  `original_dossier_id` bigint unsigned DEFAULT NULL,
  `app_id` bigint unsigned DEFAULT NULL,
  `conso_group_id` bigint unsigned DEFAULT NULL,
  `original_conso_group_id` bigint unsigned DEFAULT NULL,
  `conso_period_id` bigint unsigned DEFAULT NULL,
  `extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `original_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `book_year` int NOT NULL DEFAULT '0',
  `book_period` int NOT NULL DEFAULT '0',
  `date` date NOT NULL DEFAULT '2010-01-01',
  `book_date` date NOT NULL DEFAULT '2010-01-01',
  `journal_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `original_journal_extref` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'accounting',
  `conso_journal_extref` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `nr` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `document_nr` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `document_extref` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `external_document_nr` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `invoice_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `doc_currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `pdf` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'processed' COMMENT 'open, processed',
  `cta_extref` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `template_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `has_periodicity` tinyint(1) NOT NULL DEFAULT '0',
  `periodicity_interval` smallint unsigned NOT NULL DEFAULT '1',
  `periodicity_end_date` date DEFAULT NULL,
  `reverse_date` date DEFAULT NULL,
  `has_deferred_tax_rate` tinyint(1) NOT NULL DEFAULT '0',
  `deferred_tax_rate` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `is_adjustment` tinyint(1) NOT NULL DEFAULT '0',
  `is_generated` tinyint(1) NOT NULL DEFAULT '0',
  `is_booked_on_structure_line` tinyint(1) NOT NULL DEFAULT '0',
  `is_ic_elimination` tinyint(1) NOT NULL DEFAULT '0',
  `is_do_not_carry_forward` tinyint(1) NOT NULL DEFAULT '0',
  `is_calculate_minority_interests` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`)
  KEY `data_source_id_dossier_id` (`data_source_id`,`dossier_id`),
  KEY `dossier_id_book_year_book_period` (`dossier_id`,`book_year`,`book_period`),
  KEY `finance_process` (`dossier_id`,`is_generated`,`is_adjustment`,`type`,`journal_extref`,`book_year`,`app_id`),
  KEY `postings_workflow_id_foreign` (`workflow_id`),
  KEY `postings_parent_dossier_id_foreign` (`parent_dossier_id`),
  KEY `postings_app_id_foreign` (`app_id`),
  KEY `date` (`date`),
  KEY `postings_conso_group_id_foreign` (`conso_group_id`),
  KEY `postings_conso_period_id_foreign` (`conso_period_id`),
  KEY `postings_original_dossier_id_foreign` (`original_dossier_id`),
  KEY `dossier_id_journal_extref` (`dossier_id`,`journal_extref`),
  KEY `original_dossier_original_extref` (`original_dossier_id`,`original_extref`),
  KEY `book_period_nr` (`book_period`,`nr`),
  KEY `template_name` (`template_name`),
  KEY `type` (`type`),
  KEY `postings_original_conso_group_id_foreign` (`original_conso_group_id`),
  KEY `index_pl_bs_admin_overview` (`dossier_id`,`date`,`conso_group_id`,`original_conso_group_id`,`conso_journal_extref`,`cta_extref`),
  KEY `cta_extref` (`cta_extref`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=13764590 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
