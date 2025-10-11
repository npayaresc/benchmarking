/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `metric_group_used_metric_group` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `metric_group_id` bigint unsigned NOT NULL,
  `used_metric_group_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `metric_group_id_used_metric_group_id` (`metric_group_id`,`used_metric_group_id`),
  KEY `metric_group_used_metric_group_used_metric_group_id_foreign` (`used_metric_group_id`),
  CONSTRAINT `metric_group_used_metric_group_metric_group_id_foreign` FOREIGN KEY (`metric_group_id`) REFERENCES `metric_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `metric_group_used_metric_group_used_metric_group_id_foreign` FOREIGN KEY (`used_metric_group_id`) REFERENCES `metric_groups` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
