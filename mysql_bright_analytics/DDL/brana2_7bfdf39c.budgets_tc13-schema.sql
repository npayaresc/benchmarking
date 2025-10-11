/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `budgets_tc13` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all columns',
  `budget_type_id` bigint unsigned DEFAULT '0',
  `budget_status_id` bigint unsigned DEFAULT '0',
  `structure_id` bigint unsigned DEFAULT '0',
  `currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EUR',
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_hash` (`hash`),
  KEY `index_table_column_158` (`budget_type_id`),
  KEY `index_table_column_159` (`budget_status_id`),
  KEY `index_table_column_373` (`structure_id`),
  KEY `index_table_column_232` (`currency_code`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
