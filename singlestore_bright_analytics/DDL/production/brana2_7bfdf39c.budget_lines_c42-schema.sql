-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.budget_lines_c42-schema.sql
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
CREATE TABLE `budget_lines_c42` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all unique columns.',
  `count` int unsigned NOT NULL,
  `date` date NOT NULL,
  `ds_35_amount` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `dates_5_id` bigint unsigned DEFAULT NULL COMMENT 'FK to dates_tc4',
  `budget_items_23_id` bigint unsigned DEFAULT NULL COMMENT 'FK to budget_items_tc11',
  `budget_layer_budget_scenario_21_id` bigint unsigned DEFAULT NULL COMMENT 'FK to budget_layer_budget_scenario_tc12',
  `budgets_20_id` bigint unsigned DEFAULT NULL COMMENT 'FK to budgets_tc13',
  `dossiers_3_id` bigint unsigned DEFAULT NULL COMMENT 'FK to dossiers',
  `structure_line_id` bigint unsigned DEFAULT NULL COMMENT 'FK to structure_lines',
  PRIMARY KEY (`id`,`date`)
  KEY `idx_cluster_296` (`dates_5_id`),
  KEY `idx_cluster_297` (`budget_items_23_id`),
  KEY `idx_cluster_298` (`budget_layer_budget_scenario_21_id`),
  KEY `idx_cluster_299` (`budgets_20_id`),
  KEY `idx_cluster_300` (`dossiers_3_id`),
  KEY `structure_line_id` (`structure_line_id`),
    SORT KEY (`date`),
  SHARD KEY (`date`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=9866 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
/*!50100  */;
