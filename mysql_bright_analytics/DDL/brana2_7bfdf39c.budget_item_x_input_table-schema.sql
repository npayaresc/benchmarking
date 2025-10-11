/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `budget_item_x_input_table` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `budget_item_id` bigint unsigned NOT NULL,
  `x_input_table_id` bigint unsigned NOT NULL,
  `type` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `budget_item_x_input_table_budget_item_id_foreign` (`budget_item_id`),
  CONSTRAINT `budget_item_x_input_table_budget_item_id_foreign` FOREIGN KEY (`budget_item_id`) REFERENCES `budget_items` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
