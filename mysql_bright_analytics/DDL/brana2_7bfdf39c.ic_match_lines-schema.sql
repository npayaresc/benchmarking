/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `ic_match_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ic_match_id` bigint unsigned NOT NULL,
  `ic_transaction_line_id` bigint unsigned NOT NULL,
  `is_original` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `ic_match_lines_ic_transaction_line_id_foreign` (`ic_transaction_line_id`),
  KEY `ic_match_lines_ic_match_id_foreign` (`ic_match_id`),
  CONSTRAINT `ic_match_lines_ic_match_id_foreign` FOREIGN KEY (`ic_match_id`) REFERENCES `ic_matches` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ic_match_lines_ic_transaction_line_id_foreign` FOREIGN KEY (`ic_transaction_line_id`) REFERENCES `ic_transaction_lines` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
