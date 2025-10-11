-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.aging_lines_c10-schema.sql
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
  PRIMARY KEY (`id`,`date`),
  KEY `idx_cluster_58` (`accounts_11_id`),
  KEY `idx_cluster_59` (`companies_2_id`),
  KEY `idx_cluster_60` (`countries_1_id`),
  KEY `idx_cluster_61` (`aging_lines_13_id`),
  KEY `idx_cluster_62` (`dossiers_3_id`),
  SORT KEY (`date`)

,
  SHARD KEY (`date`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE /* AUTO_INCREMENT=164135 - SingleStore handles this in distributed mode */ COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
;
