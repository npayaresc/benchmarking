/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `pending_tasks` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dossier_id` bigint unsigned DEFAULT NULL,
  `pipeline_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `topic` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `trigger_reference_id` bigint unsigned DEFAULT NULL,
  `trigger_event` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `parameters` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `processed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `pending_tasks_created_by_foreign` (`created_by`),
  KEY `pending_tasks_updated_by_foreign` (`updated_by`),
  KEY `pending_tasks_dossier_id_foreign` (`dossier_id`),
  KEY `pending_tasks_pipeline_id_foreign` (`pipeline_id`),
  KEY `pending_tasks_trigger_reference_id_foreign` (`trigger_reference_id`),
  CONSTRAINT `pending_tasks_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `pending_tasks_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `pending_tasks_trigger_reference_id_foreign` FOREIGN KEY (`trigger_reference_id`) REFERENCES `references` (`id`) ON DELETE SET NULL,
  CONSTRAINT `pending_tasks_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=1428 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
