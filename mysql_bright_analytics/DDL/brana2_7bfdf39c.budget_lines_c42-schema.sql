/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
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
  PRIMARY KEY (`id`,`date`),
  UNIQUE KEY `index_hash_date` (`hash`,`date`),
  KEY `idx_cluster_296` (`dates_5_id`),
  KEY `idx_cluster_297` (`budget_items_23_id`),
  KEY `idx_cluster_298` (`budget_layer_budget_scenario_21_id`),
  KEY `idx_cluster_299` (`budgets_20_id`),
  KEY `idx_cluster_300` (`dossiers_3_id`),
  KEY `structure_line_id` (`structure_line_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9866 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
/*!50100 PARTITION BY RANGE (year(`date`))
(PARTITION p2011 VALUES LESS THAN (2012) ENGINE = InnoDB,
 PARTITION p2012 VALUES LESS THAN (2013) ENGINE = InnoDB,
 PARTITION p2013 VALUES LESS THAN (2014) ENGINE = InnoDB,
 PARTITION p2014 VALUES LESS THAN (2015) ENGINE = InnoDB,
 PARTITION p2015 VALUES LESS THAN (2016) ENGINE = InnoDB,
 PARTITION p2016 VALUES LESS THAN (2017) ENGINE = InnoDB,
 PARTITION p2017 VALUES LESS THAN (2018) ENGINE = InnoDB,
 PARTITION p2018 VALUES LESS THAN (2019) ENGINE = InnoDB,
 PARTITION p2019 VALUES LESS THAN (2020) ENGINE = InnoDB,
 PARTITION p2020 VALUES LESS THAN (2021) ENGINE = InnoDB,
 PARTITION p2021 VALUES LESS THAN (2022) ENGINE = InnoDB,
 PARTITION p2022 VALUES LESS THAN (2023) ENGINE = InnoDB,
 PARTITION p2023 VALUES LESS THAN (2024) ENGINE = InnoDB,
 PARTITION p2024 VALUES LESS THAN (2025) ENGINE = InnoDB,
 PARTITION p2025 VALUES LESS THAN (2026) ENGINE = InnoDB,
 PARTITION p2026 VALUES LESS THAN (2027) ENGINE = InnoDB,
 PARTITION p9999 VALUES LESS THAN MAXVALUE ENGINE = InnoDB) */;
