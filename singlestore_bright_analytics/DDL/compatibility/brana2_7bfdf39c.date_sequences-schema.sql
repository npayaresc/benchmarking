-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.date_sequences-schema.sql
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
CREATE TABLE `date_sequences` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `date` date NOT NULL,
  `date_order` int NOT NULL,
  `year_order` int NOT NULL,
  `year_month_order` int NOT NULL,
  `year_quarter_order` int NOT NULL,
  `year_half_order` int NOT NULL,
  `year_week_order` int NOT NULL,
  `year_week_4_order` int NOT NULL,
  `year_445_period_order` int NOT NULL,
  PRIMARY KEY (`id`)
,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=16384 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
