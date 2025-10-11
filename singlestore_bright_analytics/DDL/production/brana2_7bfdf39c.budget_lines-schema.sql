-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.budget_lines-schema.sql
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
CREATE TABLE `budget_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `budget_item_id` bigint unsigned NOT NULL,
  `amount` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `value1` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `value2` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `value3` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `date` date NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `budget_lines_budget_item_id_foreign` (`budget_item_id`),
  KEY `budget_lines_date_index` (`date`),
    SORT KEY (`date`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=35297 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
