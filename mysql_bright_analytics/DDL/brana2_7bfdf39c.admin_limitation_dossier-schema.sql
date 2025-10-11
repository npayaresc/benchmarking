/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `admin_limitation_dossier` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `admin_limitation_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `admin_limitation_dossier_admin_limitation_id_dossier_id_unique` (`admin_limitation_id`,`dossier_id`),
  KEY `admin_limitation_dossier_created_by_foreign` (`created_by`),
  KEY `admin_limitation_dossier_updated_by_foreign` (`updated_by`),
  KEY `admin_limitation_dossier_dossier_id_foreign` (`dossier_id`),
  CONSTRAINT `admin_limitation_dossier_admin_limitation_id_foreign` FOREIGN KEY (`admin_limitation_id`) REFERENCES `admin_limitations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `admin_limitation_dossier_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `admin_limitation_dossier_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `admin_limitation_dossier_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
