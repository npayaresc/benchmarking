-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.budget_lines-schema.sql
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
  SORT KEY (`id`, `date`)

,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE /* AUTO_INCREMENT=35297 - SingleStore handles this in distributed mode */ COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
