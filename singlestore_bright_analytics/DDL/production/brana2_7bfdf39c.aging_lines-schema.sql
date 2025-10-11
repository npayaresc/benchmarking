-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.aging_lines-schema.sql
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
CREATE TABLE `aging_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `posting_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `invoice_nr` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_settled` tinyint(1) NOT NULL DEFAULT '0',
  `is_customer` tinyint(1) NOT NULL DEFAULT '1',
  `invoice_date` date NOT NULL DEFAULT '2010-01-01',
  `due_date` date NOT NULL DEFAULT '2010-01-01',
  `projected_payment_date` date NOT NULL DEFAULT '2010-01-01',
  `reminder_date` date NOT NULL DEFAULT '2010-01-01',
  `settlement_date` date NOT NULL DEFAULT '2010-01-01',
  `invoice_amount` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `invoice_amount_open` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `doc_invoice_amount` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `doc_invoice_amount_open` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `doc_currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `invoice_info` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_private_invoice` tinyint(1) NOT NULL DEFAULT '0',
  `document_nr` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `info_1` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `info_2` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `reminders` int NOT NULL DEFAULT '0',
  `date_now` date NOT NULL DEFAULT '2010-01-01',
  `days_overdue` int NOT NULL DEFAULT '0',
  `days_overdue_category` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `data_source_id_dossier_id` (`data_source_id`,`dossier_id`),
    SORT KEY (`invoice_date`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=356809 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
