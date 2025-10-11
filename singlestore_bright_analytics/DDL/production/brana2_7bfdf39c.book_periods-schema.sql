-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.book_periods-schema.sql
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

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=2201 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
