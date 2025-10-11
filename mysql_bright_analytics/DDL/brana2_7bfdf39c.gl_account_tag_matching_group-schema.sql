/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `gl_account_tag_matching_group` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `gl_account_tag_id` bigint unsigned NOT NULL,
  `matching_group_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `gl_account_tag_matching_group_created_by_foreign` (`created_by`),
  KEY `gl_account_tag_matching_group_updated_by_foreign` (`updated_by`),
  KEY `gl_account_tag_matching_group_gl_account_tag_id_foreign` (`gl_account_tag_id`),
  KEY `gl_account_tag_matching_group_matching_group_id_foreign` (`matching_group_id`),
  CONSTRAINT `gl_account_tag_matching_group_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `gl_account_tag_matching_group_gl_account_tag_id_foreign` FOREIGN KEY (`gl_account_tag_id`) REFERENCES `gl_account_tags` (`id`) ON DELETE CASCADE,
  CONSTRAINT `gl_account_tag_matching_group_matching_group_id_foreign` FOREIGN KEY (`matching_group_id`) REFERENCES `matching_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `gl_account_tag_matching_group_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
