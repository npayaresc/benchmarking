/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `model_has_dimension_filters` (
  `dimension_filter_id` bigint unsigned NOT NULL,
  `model_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` int NOT NULL,
  KEY `dimension_filter_model_type_model_id_index` (`dimension_filter_id`,`model_type`,`model_id`),
  CONSTRAINT `model_has_dimension_filters_dimension_filter_id_foreign` FOREIGN KEY (`dimension_filter_id`) REFERENCES `dimension_filters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
