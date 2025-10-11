-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.conso_company_period_overrules-schema.sql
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
CREATE TABLE `conso_company_period_overrules` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `app_id` bigint unsigned NOT NULL,
  `company_id` bigint unsigned NOT NULL,
  `shareholder_id` bigint unsigned DEFAULT NULL,
  `conso_group_id` bigint unsigned NOT NULL,
  `conso_period_id` bigint unsigned NOT NULL,
  `conso_method` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'management',
  `control_percentage` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `ownership_percentage` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `minority_percentage` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `is_ownership_percentage_manual` tinyint(1) NOT NULL DEFAULT '0',
  `is_minority_percentage_manual` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`company_id`, `id`),
  KEY `conso_company_period_overrules_app_id_foreign` (`app_id`),
  KEY `conso_company_period_overrules_company_id_foreign` (`company_id`),
  KEY `conso_company_period_overrules_shareholder_id_foreign` (`shareholder_id`),
  KEY `conso_company_period_overrules_conso_group_id_foreign` (`conso_group_id`),
  KEY `conso_company_period_overrules_conso_period_id_foreign` (`conso_period_id`),
  SHARD KEY (`company_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
