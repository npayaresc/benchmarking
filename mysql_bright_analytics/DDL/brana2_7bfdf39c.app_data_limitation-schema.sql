/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `app_data_limitation` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `app_id` bigint unsigned NOT NULL,
  `data_limitation_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_id_data_limitation_id` (`app_id`,`data_limitation_id`),
  KEY `app_data_limitation_data_limitation_id_foreign` (`data_limitation_id`),
  CONSTRAINT `app_data_limitation_app_id_foreign` FOREIGN KEY (`app_id`) REFERENCES `apps` (`id`) ON DELETE CASCADE,
  CONSTRAINT `app_data_limitation_data_limitation_id_foreign` FOREIGN KEY (`data_limitation_id`) REFERENCES `data_limitations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
