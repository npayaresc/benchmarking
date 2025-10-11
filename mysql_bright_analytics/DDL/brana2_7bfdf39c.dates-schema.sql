/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `dates` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `date` date NOT NULL,
  `year` int NOT NULL,
  `year_month` int NOT NULL,
  `year_quarter` int NOT NULL,
  `year_half` int NOT NULL DEFAULT '0',
  `year_week` int NOT NULL,
  `year_week_4` int NOT NULL DEFAULT '0',
  `year_445_period` int NOT NULL DEFAULT '0',
  `weekday` tinyint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `date` (`date`),
  KEY `year` (`year`),
  KEY `year_month` (`year_month`),
  KEY `year_quarter` (`year_quarter`),
  KEY `year_week` (`year_week`)
) ENGINE=InnoDB AUTO_INCREMENT=10958 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
