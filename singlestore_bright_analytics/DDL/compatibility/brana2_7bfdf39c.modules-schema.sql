-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.modules-schema.sql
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
CREATE TABLE `modules` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `icon` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'finance',
  `app_limit` tinyint unsigned NOT NULL DEFAULT '3',
  `has_submodule_structures` tinyint(1) NOT NULL DEFAULT '0',
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `modules_created_by_foreign` (`created_by`),
  KEY `modules_updated_by_foreign` (`updated_by`),
  SHARD KEY (`id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=6 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
