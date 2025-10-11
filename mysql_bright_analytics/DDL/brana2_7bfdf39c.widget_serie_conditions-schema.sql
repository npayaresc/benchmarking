/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `widget_serie_conditions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `widget_serie_id` bigint unsigned NOT NULL,
  `ratio_id` bigint unsigned DEFAULT NULL,
  `operator` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'greater_than_or_equal_to',
  `type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'value',
  `value` decimal(20,4) NOT NULL,
  `style` json NOT NULL,
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `widget_serie_conditions_widget_serie_id_foreign` (`widget_serie_id`),
  KEY `widget_serie_conditions_ratio_id_foreign` (`ratio_id`),
  CONSTRAINT `widget_serie_conditions_ratio_id_foreign` FOREIGN KEY (`ratio_id`) REFERENCES `ratios` (`id`) ON DELETE CASCADE,
  CONSTRAINT `widget_serie_conditions_widget_serie_id_foreign` FOREIGN KEY (`widget_serie_id`) REFERENCES `widget_series` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=133 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
