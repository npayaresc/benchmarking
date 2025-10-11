-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.ic_transaction_line_match_suggestions-schema.sql
-- Migrated from MySQL to SingleStore
-- Generated: 2025-10-11 11:26:13
--
-- Migration Notes:
--   - Foreign keys removed (SingleStore reference-only)
--   - UNIQUE constraints removed (SingleStore limitation)
--   - Storage engine optimized based on usage pattern
--   - Shard keys added for distributed performance
--   - PRIMARY KEY/SHARD KEY validated and fixed
--   - Original MySQL partitioning converted to shard keys
--   - Redundant indexes removed

SET NAMES binary;
SET FOREIGN_KEY_CHECKS=0;

SET TIME_ZONE='+00:00' ;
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
  PRIMARY KEY (`id`)
  KEY `itl_match_suggestions_match_ic_transaction_line_id_fk` (`match_ic_transaction_line_id`),
  KEY `itl_match_suggestions_ic_transaction_line_id_fk` (`ic_transaction_line_id`),
  KEY `confidence` (`confidence`),
  KEY `top_suggestion_transaction_line_id_foreign` (`top_suggestion_transaction_line_id`),
  SHARD KEY (`id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
