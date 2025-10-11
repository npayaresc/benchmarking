-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.accounts-schema.sql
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
CREATE TABLE `accounts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `ic_company_id` bigint unsigned DEFAULT NULL,
  `suggested_ic_company_id` bigint unsigned DEFAULT NULL,
  `customer_group_id` bigint unsigned NOT NULL DEFAULT '1',
  `supplier_group_id` bigint unsigned NOT NULL DEFAULT '2',
  `ref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `vat_number` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_customer` tinyint(1) NOT NULL DEFAULT '1',
  `is_supplier` tinyint(1) NOT NULL DEFAULT '1',
  `is_ic` tinyint(1) NOT NULL DEFAULT '0',
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `postcode` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `city` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `country_code` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'BE',
  `geo_position` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `phone` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EUR',
  `account_manager` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `due_days` int NOT NULL DEFAULT '0',
  `payment_condition` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `credit_line` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `suggestion_probability` decimal(10,8) NOT NULL DEFAULT '0.00000000',
  `flagging_source` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `suggestion_source` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_suggestion_ignored` tinyint(1) NOT NULL DEFAULT '0',
  `is_suggestion_required` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `has_factoring` tinyint(1) NOT NULL DEFAULT '0',
  `factoring_percentage` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `geo_position_old` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`dossier_id`, `id`)
  KEY `data_source_id_dossier_id` (`data_source_id`,`dossier_id`),
  KEY `accounts_customer_group_id_foreign` (`customer_group_id`),
  KEY `accounts_supplier_group_id_foreign` (`supplier_group_id`),
  KEY `iccompany_id` (`ic_company_id`),
  KEY `accounts_suggested_ic_company_id_foreign` (`suggested_ic_company_id`),
  KEY `name` (`name`),
  KEY `country_code_vat_number_name` (`country_code`,`vat_number`,`name`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=49089 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
