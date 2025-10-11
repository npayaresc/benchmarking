/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_load_data_source` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_load_id` bigint unsigned NOT NULL,
  `data_source_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `data_load_id_data_source_id` (`data_load_id`,`data_source_id`),
  KEY `data_load_data_source_data_load_id_foreign` (`data_load_id`),
  KEY `data_load_data_source_data_source_id_foreign` (`data_source_id`),
  CONSTRAINT `data_load_data_source_data_load_id_foreign` FOREIGN KEY (`data_load_id`) REFERENCES `data_loads` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_load_data_source_data_source_id_foreign` FOREIGN KEY (`data_source_id`) REFERENCES `data_sources` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
