/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `dates_tc4` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `date` date NOT NULL,
  `year` int NOT NULL DEFAULT '0',
  `year_month` int NOT NULL DEFAULT '0',
  `year_quarter` int NOT NULL DEFAULT '0',
  `year_half` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_hash` (`hash`),
  KEY `index_date` (`date`),
  KEY `index_table_column_15` (`year`),
  KEY `index_table_column_16` (`year_month`),
  KEY `index_table_column_17` (`year_quarter`)
) ENGINE=InnoDB AUTO_INCREMENT=368 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
