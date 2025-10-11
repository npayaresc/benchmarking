-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.transaction_lines_c30-schema.sql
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
CREATE TABLE `transaction_lines_c30` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all unique columns.',
  `count` int unsigned NOT NULL,
  `date` date NOT NULL,
  `ds_17_amount` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `ds_17_amount_neg` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `countries_1_id` bigint unsigned DEFAULT NULL COMMENT 'FK to countries',
  `companies_2_id` bigint unsigned DEFAULT NULL COMMENT 'FK to companies',
  `dossiers_3_id` bigint unsigned DEFAULT NULL COMMENT 'FK to dossiers',
  `dates_5_id` bigint unsigned DEFAULT NULL COMMENT 'FK to dates_tc4',
  `postings_15_id` bigint unsigned DEFAULT NULL COMMENT 'FK to postings_tc1',
  `accounts_11_id` bigint unsigned DEFAULT NULL COMMENT 'FK to accounts',
  `gl_accounts_16_id` bigint unsigned DEFAULT NULL COMMENT 'FK to gl_accounts',
  `account_groups_27_id` bigint unsigned DEFAULT NULL COMMENT 'FK to account_groups',
  `account_groups_28_id` bigint unsigned DEFAULT NULL COMMENT 'FK to account_groups',
  `cost_units_7_id` bigint unsigned DEFAULT NULL COMMENT 'FK to cost_units_tc10',
  `cost_centers_6_id` bigint unsigned DEFAULT NULL COMMENT 'FK to cost_centers_tc9',
  `countries_62_id` bigint unsigned DEFAULT NULL COMMENT 'FK to countries',
  `mapping_line_id` bigint unsigned DEFAULT NULL COMMENT 'FK to x_mapping_2_lines',
  PRIMARY KEY (`id`,`date`),
  KEY `idx_cluster_198` (`countries_1_id`),
  KEY `idx_cluster_199` (`companies_2_id`),
  KEY `idx_cluster_200` (`dossiers_3_id`),
  KEY `idx_cluster_201` (`dates_5_id`),
  KEY `idx_cluster_202` (`postings_15_id`),
  KEY `idx_cluster_203` (`accounts_11_id`),
  KEY `idx_cluster_204` (`gl_accounts_16_id`),
  KEY `idx_cluster_283` (`account_groups_27_id`),
  KEY `idx_cluster_285` (`account_groups_28_id`),
  KEY `idx_cluster_294` (`cost_units_7_id`),
  KEY `idx_cluster_295` (`cost_centers_6_id`),
  KEY `idx_cluster_345` (`countries_62_id`),
  KEY `mapping_line_id` (`mapping_line_id`),
  SORT KEY (`date`)

,
  SHARD KEY (`date`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE /* AUTO_INCREMENT=501269 - SingleStore handles this in distributed mode */ COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
;
