-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.ic_match_lines-schema.sql
-- Migrated from MySQL to SingleStore
--
-- Notes:
--   - Foreign keys are reference-only (not enforced)
--   - Storage engine chosen based on table usage pattern
--   - Shard keys added for distributed performance
--   - Original partitioning converted to shard keys

SET NAMES binary;
SET FOREIGN_KEY_CHECKS=0;

SET TIME_ZONE='+00:00' ;
CREATE TABLE `ic_match_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ic_match_id` bigint unsigned NOT NULL,
  `ic_transaction_line_id` bigint unsigned NOT NULL,
  `is_original` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `ic_match_lines_ic_transaction_line_id_foreign` (`ic_transaction_line_id`),
  KEY `ic_match_lines_ic_match_id_foreign` (`ic_match_id`),
  SORT KEY (`id`)

,
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to COLUMNSTORE COLUMNSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
