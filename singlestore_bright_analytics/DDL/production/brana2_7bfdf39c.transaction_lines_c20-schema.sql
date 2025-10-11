-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.transaction_lines_c20-schema.sql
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
CREATE TABLE `transaction_lines_c20` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all unique columns.',
  `count` int unsigned NOT NULL,
  `date` date NOT NULL,
  `ds_17_amount` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `ds_17_amount_neg` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `dates_5_id` bigint unsigned DEFAULT NULL COMMENT 'FK to dates',
  `accounts_11_id` bigint unsigned DEFAULT NULL COMMENT 'FK to accounts_tc3',
  `companies_2_id` bigint unsigned DEFAULT NULL COMMENT 'FK to companies',
  `cost_centers_6_id` bigint unsigned DEFAULT NULL COMMENT 'FK to cost_centers',
  `cost_units_7_id` bigint unsigned DEFAULT NULL COMMENT 'FK to cost_units',
  `postings_15_id` bigint unsigned DEFAULT NULL COMMENT 'FK to postings_tc1',
  `dossiers_3_id` bigint unsigned DEFAULT NULL COMMENT 'FK to dossiers',
  `countries_1_id` bigint unsigned DEFAULT NULL COMMENT 'FK to countries',
  `projects_9_id` bigint unsigned DEFAULT NULL COMMENT 'FK to projects',
  `structure_line_id` bigint unsigned DEFAULT NULL COMMENT 'FK to structure_lines',
  PRIMARY KEY (`id`,`date`)
  KEY `idx_cluster_128` (`dates_5_id`),
  KEY `idx_cluster_129` (`accounts_11_id`),
  KEY `idx_cluster_130` (`companies_2_id`),
  KEY `idx_cluster_131` (`cost_centers_6_id`),
  KEY `idx_cluster_132` (`cost_units_7_id`),
  KEY `idx_cluster_133` (`postings_15_id`),
  KEY `idx_cluster_134` (`dossiers_3_id`),
  KEY `idx_cluster_143` (`countries_1_id`),
  KEY `idx_cluster_348` (`projects_9_id`),
  KEY `structure_line_id` (`structure_line_id`),
    SORT KEY (`date`),
  SHARD KEY (`date`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=214018 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
/*!50100  */;
