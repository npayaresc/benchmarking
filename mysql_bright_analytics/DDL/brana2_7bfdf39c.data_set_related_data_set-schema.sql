/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_set_related_data_set` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_id` bigint unsigned NOT NULL,
  `related_data_set_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `data_set_id_related_data_set_id` (`data_set_id`,`related_data_set_id`),
  KEY `data_set_related_data_set_data_set_id_foreign` (`data_set_id`),
  KEY `data_set_related_data_set_related_data_set_id_foreign` (`related_data_set_id`),
  CONSTRAINT `data_set_related_data_set_data_set_id_foreign` FOREIGN KEY (`data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_set_related_data_set_related_data_set_id_foreign` FOREIGN KEY (`related_data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=238 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
