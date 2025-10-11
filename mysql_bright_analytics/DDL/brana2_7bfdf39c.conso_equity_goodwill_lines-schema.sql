/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `conso_equity_goodwill_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `conso_equity_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `parent_dossier_id` bigint unsigned NOT NULL,
  `gl_account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `doc_debit` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `doc_credit` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `conso_equity_goodwill_lines_conso_equity_id_foreign` (`conso_equity_id`),
  KEY `conso_equity_goodwill_lines_dossier_id_foreign` (`dossier_id`),
  KEY `conso_equity_goodwill_lines_parent_dossier_id_foreign` (`parent_dossier_id`),
  CONSTRAINT `conso_equity_goodwill_lines_conso_equity_id_foreign` FOREIGN KEY (`conso_equity_id`) REFERENCES `conso_equities` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_equity_goodwill_lines_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_equity_goodwill_lines_parent_dossier_id_foreign` FOREIGN KEY (`parent_dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
