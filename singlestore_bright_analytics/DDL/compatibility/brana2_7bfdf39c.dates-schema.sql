-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.dates-schema.sql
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
  PRIMARY KEY (`id`),
  KEY `year` (`year`),
  KEY `year_month` (`year_month`),
  KEY `year_quarter` (`year_quarter`),
  KEY `year_week` (`year_week`)
,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=10958 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
