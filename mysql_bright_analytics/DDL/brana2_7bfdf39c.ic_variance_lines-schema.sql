/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `ic_variance_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ic_variance_id` bigint unsigned NOT NULL,
  `debit_gl_account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `credit_gl_account_extref` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `debit_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `credit_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `amount_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `sorting` int NOT NULL DEFAULT '0',
  `has_ic_partner` tinyint(1) NOT NULL DEFAULT '0',
  `is_amount_reversed` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ic_variance_lines_ic_variance_id_foreign` (`ic_variance_id`),
  CONSTRAINT `ic_variance_lines_ic_variance_id_foreign` FOREIGN KEY (`ic_variance_id`) REFERENCES `ic_variances` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
