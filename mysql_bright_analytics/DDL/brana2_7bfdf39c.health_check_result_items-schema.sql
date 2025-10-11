/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `health_check_result_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `health_check_result_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned DEFAULT NULL,
  `status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `params` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `health_check_result_items_health_check_result_id_foreign` (`health_check_result_id`),
  KEY `health_check_result_items_dossier_id_foreign` (`dossier_id`),
  CONSTRAINT `health_check_result_items_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `health_check_result_items_health_check_result_id_foreign` FOREIGN KEY (`health_check_result_id`) REFERENCES `health_check_results` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=194773 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
