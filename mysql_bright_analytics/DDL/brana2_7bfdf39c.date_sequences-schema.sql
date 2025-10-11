/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `date_sequences` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `date` date NOT NULL,
  `date_order` int NOT NULL,
  `year_order` int NOT NULL,
  `year_month_order` int NOT NULL,
  `year_quarter_order` int NOT NULL,
  `year_half_order` int NOT NULL,
  `year_week_order` int NOT NULL,
  `year_week_4_order` int NOT NULL,
  `year_445_period_order` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `date` (`date`),
  UNIQUE KEY `date_order_date` (`date_order`,`date`),
  UNIQUE KEY `year_order_date` (`year_order`,`date`),
  UNIQUE KEY `year_month_order_date` (`year_month_order`,`date`),
  UNIQUE KEY `year_quarter_order_date` (`year_quarter_order`,`date`),
  UNIQUE KEY `year_half_order_date` (`year_half_order`,`date`),
  UNIQUE KEY `year_week_order_date` (`year_week_order`,`date`),
  UNIQUE KEY `year_week_4_order_date` (`year_week_4_order`,`date`),
  UNIQUE KEY `year_445_period_order_date` (`year_445_period_order`,`date`),
  UNIQUE KEY `year_quarter_order_year_month_order_date` (`year_quarter_order`,`year_month_order`,`date`)
) ENGINE=InnoDB AUTO_INCREMENT=16384 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
