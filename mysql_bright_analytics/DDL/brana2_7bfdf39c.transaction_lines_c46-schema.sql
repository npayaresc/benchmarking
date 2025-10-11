/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `transaction_lines_c46` (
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
  `cost_centers_6_id` bigint unsigned DEFAULT NULL COMMENT 'FK to cost_centers',
  `countries_62_id` bigint unsigned DEFAULT NULL COMMENT 'FK to countries',
  `mapping_line_id` bigint unsigned DEFAULT NULL COMMENT 'FK to x_mapping_2_lines',
  PRIMARY KEY (`id`,`date`),
  UNIQUE KEY `index_hash_date` (`hash`,`date`),
  KEY `idx_cluster_325` (`countries_1_id`),
  KEY `idx_cluster_326` (`companies_2_id`),
  KEY `idx_cluster_327` (`dossiers_3_id`),
  KEY `idx_cluster_328` (`dates_5_id`),
  KEY `idx_cluster_329` (`postings_15_id`),
  KEY `idx_cluster_330` (`accounts_11_id`),
  KEY `idx_cluster_331` (`gl_accounts_16_id`),
  KEY `idx_cluster_332` (`account_groups_27_id`),
  KEY `idx_cluster_333` (`account_groups_28_id`),
  KEY `idx_cluster_334` (`cost_centers_6_id`),
  KEY `idx_cluster_347` (`countries_62_id`),
  KEY `mapping_line_id` (`mapping_line_id`)
) ENGINE=InnoDB AUTO_INCREMENT=501828 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
/*!50100 PARTITION BY RANGE (year(`date`))
(PARTITION p2020 VALUES LESS THAN (2021) ENGINE = InnoDB,
 PARTITION p2021 VALUES LESS THAN (2022) ENGINE = InnoDB,
 PARTITION p2022 VALUES LESS THAN (2023) ENGINE = InnoDB,
 PARTITION p2023 VALUES LESS THAN (2024) ENGINE = InnoDB,
 PARTITION p2024 VALUES LESS THAN (2025) ENGINE = InnoDB,
 PARTITION p2025 VALUES LESS THAN (2026) ENGINE = InnoDB,
 PARTITION p2026 VALUES LESS THAN (2027) ENGINE = InnoDB,
 PARTITION p9999 VALUES LESS THAN MAXVALUE ENGINE = InnoDB) */;
