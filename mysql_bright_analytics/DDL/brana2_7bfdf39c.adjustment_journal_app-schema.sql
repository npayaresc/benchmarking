/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `adjustment_journal_app` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `adjustment_journal_id` bigint unsigned NOT NULL,
  `app_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `adjustment_journal_id_app_id` (`adjustment_journal_id`,`app_id`),
  KEY `adjustment_journal_conso_circle_created_by_foreign` (`created_by`),
  KEY `adjustment_journal_conso_circle_updated_by_foreign` (`updated_by`),
  KEY `adjustment_journal_conso_circle_app_id_foreign` (`app_id`),
  CONSTRAINT `adjustment_journal_conso_circle_adjustment_journal_id_foreign` FOREIGN KEY (`adjustment_journal_id`) REFERENCES `adjustment_journals` (`id`) ON DELETE CASCADE,
  CONSTRAINT `adjustment_journal_conso_circle_app_id_foreign` FOREIGN KEY (`app_id`) REFERENCES `apps` (`id`) ON DELETE CASCADE,
  CONSTRAINT `adjustment_journal_conso_circle_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `adjustment_journal_conso_circle_updated_by_foreign` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
