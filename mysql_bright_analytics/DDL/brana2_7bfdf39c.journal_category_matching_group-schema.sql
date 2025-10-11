/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `journal_category_matching_group` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `journal_category` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `matching_group_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `journal_category_matching_group_matching_group_id_foreign` (`matching_group_id`),
  KEY `journal_category` (`journal_category`),
  CONSTRAINT `journal_category_matching_group_matching_group_id_foreign` FOREIGN KEY (`matching_group_id`) REFERENCES `matching_groups` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
