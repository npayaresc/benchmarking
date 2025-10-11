/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `health_check_results` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `health_check_id` bigint unsigned NOT NULL,
  `health_check_batch_id` bigint unsigned NOT NULL,
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `health_check_results_health_check_id_foreign` (`health_check_id`),
  KEY `health_check_results_health_check_batch_id_foreign` (`health_check_batch_id`),
  CONSTRAINT `health_check_results_health_check_batch_id_foreign` FOREIGN KEY (`health_check_batch_id`) REFERENCES `health_check_batches` (`id`) ON DELETE CASCADE,
  CONSTRAINT `health_check_results_health_check_id_foreign` FOREIGN KEY (`health_check_id`) REFERENCES `health_checks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=23542 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
