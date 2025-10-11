/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `dimension_filter_segment_preset` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dimension_filter_id` bigint unsigned NOT NULL,
  `segment_preset_id` bigint unsigned NOT NULL,
  `sorting` tinyint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `dimension_filter_id_segment_preset_id` (`dimension_filter_id`,`segment_preset_id`),
  KEY `dimension_filter_segment_preset_segment_preset_id_foreign` (`segment_preset_id`),
  CONSTRAINT `dimension_filter_segment_preset_dimension_filter_id_foreign` FOREIGN KEY (`dimension_filter_id`) REFERENCES `dimension_filters` (`id`) ON DELETE CASCADE,
  CONSTRAINT `dimension_filter_segment_preset_segment_preset_id_foreign` FOREIGN KEY (`segment_preset_id`) REFERENCES `segment_presets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
