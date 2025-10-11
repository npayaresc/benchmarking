-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.dates_tc4-schema.sql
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
CREATE TABLE `dates_tc4` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `date` date NOT NULL,
  `year` int NOT NULL DEFAULT '0',
  `year_month` int NOT NULL DEFAULT '0',
  `year_quarter` int NOT NULL DEFAULT '0',
  `year_half` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
  KEY `index_date` (`date`),
  KEY `index_table_column_15` (`year`),
  KEY `index_table_column_16` (`year_month`),
  KEY `index_table_column_17` (`year_quarter`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=368 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
