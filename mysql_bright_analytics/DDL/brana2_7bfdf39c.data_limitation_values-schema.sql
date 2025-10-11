/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_limitation_values` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_limitation_id` bigint unsigned NOT NULL,
  `user_id` int unsigned NOT NULL,
  `value` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `data_limitation_values_data_limitation_id_user_id_value_unique` (`data_limitation_id`,`user_id`,`value`),
  KEY `data_limitation_values_user_id_foreign` (`user_id`),
  CONSTRAINT `data_limitation_values_data_limitation_id_foreign` FOREIGN KEY (`data_limitation_id`) REFERENCES `data_limitations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_limitation_values_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=55 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
