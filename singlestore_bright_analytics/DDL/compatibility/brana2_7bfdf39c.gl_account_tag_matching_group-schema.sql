-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.gl_account_tag_matching_group-schema.sql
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
CREATE TABLE `gl_account_tag_matching_group` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `gl_account_tag_id` bigint unsigned NOT NULL,
  `matching_group_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `gl_account_tag_matching_group_created_by_foreign` (`created_by`),
  KEY `gl_account_tag_matching_group_updated_by_foreign` (`updated_by`),
  KEY `gl_account_tag_matching_group_gl_account_tag_id_foreign` (`gl_account_tag_id`),
  KEY `gl_account_tag_matching_group_matching_group_id_foreign` (`matching_group_id`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=8 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
