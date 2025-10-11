-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.aging_lines_c10-schema.sql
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
CREATE TABLE `aging_lines_c10` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all unique columns.',
  `count` int unsigned NOT NULL,
  `date` date NOT NULL,
  `ds_13_invoice_amount_open` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `accounts_11_id` bigint unsigned DEFAULT NULL COMMENT 'FK to accounts',
  `companies_2_id` bigint unsigned DEFAULT NULL COMMENT 'FK to companies',
  `countries_1_id` bigint unsigned DEFAULT NULL COMMENT 'FK to countries',
  `aging_lines_13_id` bigint unsigned DEFAULT NULL COMMENT 'FK to aging_lines_tc5',
  `dossiers_3_id` bigint unsigned DEFAULT NULL COMMENT 'FK to dossiers',
  PRIMARY KEY (`id`,`date`)
  KEY `idx_cluster_58` (`accounts_11_id`),
  KEY `idx_cluster_59` (`companies_2_id`),
  KEY `idx_cluster_60` (`countries_1_id`),
  KEY `idx_cluster_61` (`aging_lines_13_id`),
  KEY `idx_cluster_62` (`dossiers_3_id`),
    SORT KEY (`date`),
  SHARD KEY (`date`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=164135 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
/*!50100  */;
