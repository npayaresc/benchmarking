-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.book_periods-schema.sql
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
CREATE TABLE `book_periods` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `book_year_id` bigint unsigned NOT NULL,
  `period` int NOT NULL,
  `start_date` date NOT NULL DEFAULT '2010-01-01',
  `end_date` date NOT NULL DEFAULT '2010-01-01',
  `calendar_date` date NOT NULL,
  `is_opening` tinyint(1) NOT NULL DEFAULT '0',
  `is_closing` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `book_periods_book_year_id_foreign` (`book_year_id`),
  KEY `book_year_id_calendar_date` (`book_year_id`,`calendar_date`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=2201 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
