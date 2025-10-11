/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `tables` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `table_group_id` bigint unsigned NOT NULL DEFAULT '1',
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `v1_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `post_import_hook` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `label` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `records_count` int unsigned NOT NULL DEFAULT '0',
  `is_manageable` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Enables incremental load and input',
  `is_importable` tinyint(1) NOT NULL DEFAULT '1',
  `is_virtual` tinyint(1) NOT NULL DEFAULT '0',
  `is_used_in_workflows` tinyint(1) NOT NULL DEFAULT '0',
  `has_dossier_dependency` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tables_name_unique` (`name`),
  KEY `tables_created_by_foreign` (`created_by`),
  KEY `tables_updated_by_foreign` (`updated_by`),
  KEY `tables_table_group_id_foreign` (`table_group_id`),
  CONSTRAINT `tables_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `tables_table_group_id_foreign` FOREIGN KEY (`table_group_id`) REFERENCES `table_groups` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `tables_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=79 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
