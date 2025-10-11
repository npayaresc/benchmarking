-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.budget_item_x_input_table-schema.sql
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
CREATE TABLE `budget_item_x_input_table` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `budget_item_id` bigint unsigned NOT NULL,
  `x_input_table_id` bigint unsigned NOT NULL,
  `type` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `budget_item_x_input_table_budget_item_id_foreign` (`budget_item_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
