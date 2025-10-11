/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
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
  UNIQUE KEY `index_hash_date` (`hash`,`date`),
  KEY `idx_cluster_58` (`accounts_11_id`),
  KEY `idx_cluster_59` (`companies_2_id`),
  KEY `idx_cluster_60` (`countries_1_id`),
  KEY `idx_cluster_61` (`aging_lines_13_id`),
  KEY `idx_cluster_62` (`dossiers_3_id`)
) ENGINE=InnoDB AUTO_INCREMENT=164135 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
/*!50100 PARTITION BY RANGE (year(`date`))
(PARTITION p9999 VALUES LESS THAN MAXVALUE ENGINE = InnoDB) */;
