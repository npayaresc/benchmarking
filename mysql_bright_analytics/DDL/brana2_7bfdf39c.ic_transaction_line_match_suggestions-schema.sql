/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `ic_transaction_line_match_suggestions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ic_transaction_line_id` bigint unsigned NOT NULL,
  `match_ic_transaction_line_id` bigint unsigned NOT NULL,
  `top_suggestion_transaction_line_id` bigint unsigned DEFAULT NULL,
  `data_hash` int unsigned NOT NULL DEFAULT '0',
  `confidence` decimal(10,8) DEFAULT NULL COMMENT 'The confidence is a number obtained after post-processing in which match suggestions are iteratively fixed to guarantee 1-1 match suggestions.',
  `probability` decimal(10,8) DEFAULT NULL COMMENT 'The probability is an intermediate result that the AI predicts (= probability that a suggestion is a match).',
  `is_suggestion_required` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ic_transaction_line_match_suggestions_hash_unique` (`hash`),
  KEY `itl_match_suggestions_match_ic_transaction_line_id_fk` (`match_ic_transaction_line_id`),
  KEY `itl_match_suggestions_ic_transaction_line_id_fk` (`ic_transaction_line_id`),
  KEY `confidence` (`confidence`),
  KEY `top_suggestion_transaction_line_id_foreign` (`top_suggestion_transaction_line_id`),
  CONSTRAINT `itl_match_suggestions_ic_transaction_line_id_fk` FOREIGN KEY (`ic_transaction_line_id`) REFERENCES `ic_transaction_lines` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `itl_match_suggestions_match_ic_transaction_line_id_fk` FOREIGN KEY (`match_ic_transaction_line_id`) REFERENCES `ic_transaction_lines` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `top_suggestion_transaction_line_id_foreign` FOREIGN KEY (`top_suggestion_transaction_line_id`) REFERENCES `ic_transaction_lines` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
