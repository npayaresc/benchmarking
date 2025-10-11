-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.transaction_lines_c26-schema.sql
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
CREATE TABLE `transaction_lines_c26` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all unique columns.',
  `count` int unsigned NOT NULL,
  `date` date NOT NULL,
  `ds_17_amount` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `ds_17_amount_neg` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `accounts_11_id` bigint unsigned DEFAULT NULL COMMENT 'FK to accounts',
  `companies_2_id` bigint unsigned DEFAULT NULL COMMENT 'FK to companies',
  `dates_5_id` bigint unsigned DEFAULT NULL COMMENT 'FK to dates',
  `dossiers_3_id` bigint unsigned DEFAULT NULL COMMENT 'FK to dossiers',
  `gl_accounts_16_id` bigint unsigned DEFAULT NULL COMMENT 'FK to gl_accounts',
  `ic_partners_10_id` bigint unsigned DEFAULT NULL COMMENT 'FK to ic_partners',
  `postings_15_id` bigint unsigned DEFAULT NULL COMMENT 'FK to postings_tc1',
  `countries_1_id` bigint unsigned DEFAULT NULL COMMENT 'FK to countries',
  PRIMARY KEY (`id`,`date`)
  KEY `idx_cluster_171` (`accounts_11_id`),
  KEY `idx_cluster_172` (`companies_2_id`),
  KEY `idx_cluster_173` (`dates_5_id`),
  KEY `idx_cluster_174` (`dossiers_3_id`),
  KEY `idx_cluster_175` (`gl_accounts_16_id`),
  KEY `idx_cluster_176` (`ic_partners_10_id`),
  KEY `idx_cluster_177` (`postings_15_id`),
  KEY `idx_cluster_178` (`countries_1_id`),
    SORT KEY (`date`),
  SHARD KEY (`date`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE AUTO_INCREMENT=1134737 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
/*!50100  */;
