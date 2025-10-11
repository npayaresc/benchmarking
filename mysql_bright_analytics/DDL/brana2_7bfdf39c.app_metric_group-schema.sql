/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `app_metric_group` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `app_id` bigint unsigned NOT NULL,
  `metric_group_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_id_metric_group_id` (`app_id`,`metric_group_id`),
  KEY `app_ratio_group_app_id_foreign` (`app_id`),
  KEY `app_ratio_group_ratio_group_id_foreign` (`metric_group_id`),
  CONSTRAINT `app_metric_group_metric_group_id_foreign` FOREIGN KEY (`metric_group_id`) REFERENCES `metric_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `app_ratio_group_app_id_foreign` FOREIGN KEY (`app_id`) REFERENCES `apps` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=142 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
