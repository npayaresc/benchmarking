-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.dates_tc4-schema.sql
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
CREATE TABLE `dates_tc4` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `date` date NOT NULL,
  `year` int NOT NULL DEFAULT '0',
  `year_month` int NOT NULL DEFAULT '0',
  `year_quarter` int NOT NULL DEFAULT '0',
  `year_half` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `index_date` (`date`),
  KEY `index_table_column_15` (`year`),
  KEY `index_table_column_16` (`year_month`),
  KEY `index_table_column_17` (`year_quarter`)
,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=368 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
