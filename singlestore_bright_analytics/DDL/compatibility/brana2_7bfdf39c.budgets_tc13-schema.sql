-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.budgets_tc13-schema.sql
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
CREATE TABLE `budgets_tc13` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all columns',
  `budget_type_id` bigint unsigned DEFAULT '0',
  `budget_status_id` bigint unsigned DEFAULT '0',
  `structure_id` bigint unsigned DEFAULT '0',
  `currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EUR',
  PRIMARY KEY (`id`),
  KEY `index_table_column_158` (`budget_type_id`),
  KEY `index_table_column_159` (`budget_status_id`),
  KEY `index_table_column_373` (`structure_id`),
  KEY `index_table_column_232` (`currency_code`)
,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=13 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
