-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.gl_account_tag_gl_account_template_line-schema.sql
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
CREATE TABLE `gl_account_tag_gl_account_template_line` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `gl_account_tag_id` bigint unsigned NOT NULL,
  `gl_account_template_line_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `gl_account_tag_id_fk` (`gl_account_tag_id`),
  KEY `gl_account_template_line_id_fk` (`gl_account_template_line_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
