/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `gl_account_ic_gl_account` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `gl_account_id` bigint unsigned NOT NULL,
  `ic_gl_account_dossier_id` bigint unsigned NOT NULL,
  `ic_gl_account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `gl_account_ic_gl_account_gl_account_id_foreign` (`gl_account_id`),
  KEY `gl_account_ic_gl_account_ic_gl_account_dossier_id_foreign` (`ic_gl_account_dossier_id`),
  CONSTRAINT `gl_account_ic_gl_account_gl_account_id_foreign` FOREIGN KEY (`gl_account_id`) REFERENCES `gl_accounts` (`id`),
  CONSTRAINT `gl_account_ic_gl_account_ic_gl_account_dossier_id_foreign` FOREIGN KEY (`ic_gl_account_dossier_id`) REFERENCES `dossiers` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
