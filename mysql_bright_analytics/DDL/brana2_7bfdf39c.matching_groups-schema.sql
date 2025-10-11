/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `matching_groups` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `leading_matching_group_id` bigint unsigned DEFAULT NULL,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `currency_margin` decimal(20,4) NOT NULL DEFAULT '0.1500',
  `confidence_margin` decimal(20,4) NOT NULL DEFAULT '0.2000',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `matching_groups_created_by_foreign` (`created_by`),
  KEY `matching_groups_updated_by_foreign` (`updated_by`),
  KEY `matching_groups_leading_matching_group_id_foreign` (`leading_matching_group_id`),
  CONSTRAINT `matching_groups_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `matching_groups_leading_matching_group_id_foreign` FOREIGN KEY (`leading_matching_group_id`) REFERENCES `matching_groups` (`id`),
  CONSTRAINT `matching_groups_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
