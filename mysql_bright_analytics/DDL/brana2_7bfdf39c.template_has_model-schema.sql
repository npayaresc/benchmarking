/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `template_has_model` (
  `template_id` bigint unsigned NOT NULL,
  `original_model_id` bigint unsigned NOT NULL,
  `model_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint unsigned NOT NULL,
  `is_modified` tinyint(1) NOT NULL DEFAULT '0',
  UNIQUE KEY `template_has_model_template_id_model_type_model_id_unique` (`template_id`,`model_type`,`model_id`),
  CONSTRAINT `template_has_model_template_id_foreign` FOREIGN KEY (`template_id`) REFERENCES `templates` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
