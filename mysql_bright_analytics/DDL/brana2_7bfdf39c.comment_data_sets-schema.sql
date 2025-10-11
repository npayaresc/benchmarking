/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `comment_data_sets` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_id` bigint unsigned DEFAULT NULL,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `comment_data_sets_created_by_foreign` (`created_by`),
  KEY `comment_data_sets_updated_by_foreign` (`updated_by`),
  KEY `comment_data_sets_data_set_id_foreign` (`data_set_id`),
  CONSTRAINT `comment_data_sets_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `comment_data_sets_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE SET NULL,
  CONSTRAINT `comment_data_sets_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
