/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `conso_equity_amortization_group_gl_accounts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `conso_equity_amortization_group_id` bigint unsigned NOT NULL,
  `gl_account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gl_account_dossier_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `amortization_group_id_foreign` (`conso_equity_amortization_group_id`),
  KEY `amortization_group_gl_account_dossier_id_foreign` (`gl_account_dossier_id`),
  CONSTRAINT `amortization_group_gl_account_dossier_id_foreign` FOREIGN KEY (`gl_account_dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `amortization_group_id_foreign` FOREIGN KEY (`conso_equity_amortization_group_id`) REFERENCES `conso_equity_amortization_groups` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
