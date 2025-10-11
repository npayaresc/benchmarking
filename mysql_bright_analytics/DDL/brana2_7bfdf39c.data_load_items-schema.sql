/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_load_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_load_id` bigint unsigned NOT NULL,
  `item_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `item_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `data_load_items_created_by_foreign` (`created_by`),
  KEY `data_load_items_updated_by_foreign` (`updated_by`),
  KEY `data_load_items_data_load_id_foreign` (`data_load_id`),
  CONSTRAINT `data_load_items_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `data_load_items_data_load_id_foreign` FOREIGN KEY (`data_load_id`) REFERENCES `data_loads` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_load_items_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=54 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
