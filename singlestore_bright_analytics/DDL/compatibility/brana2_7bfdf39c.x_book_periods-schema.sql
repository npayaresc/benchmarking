-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.x_book_periods-schema.sql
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
CREATE TABLE `x_book_periods` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned DEFAULT NULL,
  `year` int NOT NULL DEFAULT '0',
  `period` int NOT NULL DEFAULT '0',
  `calendar_date` date NOT NULL DEFAULT '2010-01-01',
  `generate_opening_balance` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Indicates if the opening balance should be generated for the book year',
  `generate_result_previous_period` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Indicates if the result of previous period should be generated for the book year',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `x_book_periods_data_source_id_foreign` (`data_source_id`),
  KEY `x_book_periods_dossier_id_foreign` (`dossier_id`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
