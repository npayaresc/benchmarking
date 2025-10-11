/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `conso_groups` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `conso_level_id` bigint unsigned NOT NULL,
  `parent_id` bigint unsigned DEFAULT NULL,
  `parent_dossier_id` bigint unsigned NOT NULL,
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `currency_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EUR',
  `color` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `conso_groups_created_by_foreign` (`created_by`),
  KEY `conso_groups_updated_by_foreign` (`updated_by`),
  KEY `conso_groups_conso_level_id_foreign` (`conso_level_id`),
  KEY `conso_groups_parent_id_foreign` (`parent_id`),
  KEY `conso_groups_parent_dossier_id_foreign` (`parent_dossier_id`),
  CONSTRAINT `conso_groups_conso_level_id_foreign` FOREIGN KEY (`conso_level_id`) REFERENCES `conso_levels` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_groups_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `conso_groups_parent_dossier_id_foreign` FOREIGN KEY (`parent_dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_groups_parent_id_foreign` FOREIGN KEY (`parent_id`) REFERENCES `conso_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_groups_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
