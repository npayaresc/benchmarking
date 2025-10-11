-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.budget_layer_budget_scenario-schema.sql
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
CREATE TABLE `budget_layer_budget_scenario` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `budget_layer_id` bigint unsigned NOT NULL,
  `budget_scenario_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `budget_layer_budget_scenario_budget_layer_id_foreign` (`budget_layer_id`),
  KEY `budget_layer_budget_scenario_budget_scenario_id_foreign` (`budget_scenario_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=307 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
