/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `gl_account_template_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `gl_account_template_id` bigint unsigned NOT NULL,
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'equals_to',
  `value1` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `value2` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_ic_excluded` tinyint(1) NOT NULL DEFAULT '0',
  `is_historical_currency_rate` tinyint(1) NOT NULL DEFAULT '0',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `gl_account_template_lines_gl_account_template_id_foreign` (`gl_account_template_id`),
  CONSTRAINT `gl_account_template_lines_gl_account_template_id_foreign` FOREIGN KEY (`gl_account_template_id`) REFERENCES `gl_account_templates` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
