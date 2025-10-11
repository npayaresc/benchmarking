-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.cash_planning_lines-schema.sql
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
CREATE TABLE `cash_planning_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cash_planning_id` bigint unsigned NOT NULL,
  `value` decimal(20,4) NOT NULL,
  `document_date` date NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cash_planning_lines_cash_planning_id_foreign` (`cash_planning_id`),
  SORT KEY (`id`, `created_at`)

,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE /* AUTO_INCREMENT=6 - SingleStore handles this in distributed mode */ COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
