/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `x_book_periods` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned DEFAULT NULL,
  `year` int NOT NULL DEFAULT '0',
  `period` int NOT NULL DEFAULT '0',
  `calendar_date` date NOT NULL DEFAULT '2010-01-01',
  `generate_opening_balance` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Indicates if the opening balance should be generated for the book year',
  `generate_result_previous_period` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Indicates if the result of previous period should be generated for the book year',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `x_book_periods_data_source_id_foreign` (`data_source_id`),
  KEY `x_book_periods_dossier_id_foreign` (`dossier_id`),
  CONSTRAINT `x_book_periods_data_source_id_foreign` FOREIGN KEY (`data_source_id`) REFERENCES `data_sources` (`id`) ON DELETE CASCADE,
  CONSTRAINT `x_book_periods_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
