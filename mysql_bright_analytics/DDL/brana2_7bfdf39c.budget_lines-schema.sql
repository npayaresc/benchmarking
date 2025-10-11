/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `budget_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `budget_item_id` bigint unsigned NOT NULL,
  `amount` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `value1` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `value2` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `value3` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `date` date NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `budget_lines_budget_item_id_foreign` (`budget_item_id`),
  KEY `budget_lines_date_index` (`date`),
  CONSTRAINT `budget_lines_budget_item_id_foreign` FOREIGN KEY (`budget_item_id`) REFERENCES `budget_items` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=35297 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
