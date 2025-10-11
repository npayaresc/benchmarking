/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `mappings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `fact_data_set_id` bigint unsigned NOT NULL,
  `structure_id` bigint unsigned NOT NULL,
  `is_excluded_dossiers` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `mappings_fact_data_set_id_foreign` (`fact_data_set_id`),
  KEY `mappings_structure_id_foreign` (`structure_id`),
  CONSTRAINT `mappings_fact_data_set_id_foreign` FOREIGN KEY (`fact_data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `mappings_structure_id_foreign` FOREIGN KEY (`structure_id`) REFERENCES `structures` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
