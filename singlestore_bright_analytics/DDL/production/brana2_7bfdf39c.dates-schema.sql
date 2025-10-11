-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.dates-schema.sql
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
CREATE TABLE `dates` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `date` date NOT NULL,
  `year` int NOT NULL,
  `year_month` int NOT NULL,
  `year_quarter` int NOT NULL,
  `year_half` int NOT NULL DEFAULT '0',
  `year_week` int NOT NULL,
  `year_week_4` int NOT NULL DEFAULT '0',
  `year_445_period` int NOT NULL DEFAULT '0',
  `weekday` tinyint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
  KEY `year` (`year`),
  KEY `year_month` (`year_month`),
  KEY `year_quarter` (`year_quarter`),
  KEY `year_week` (`year_week`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE AUTO_INCREMENT=10958 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
