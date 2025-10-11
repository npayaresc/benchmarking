-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.model_has_roles-schema.sql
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
CREATE TABLE `model_has_roles` (
  `role_id` bigint unsigned NOT NULL,
  `model_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` bigint unsigned NOT NULL,
  `action` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `value` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `v1_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`role_id`,`model_type`,`model_id`,`action`),
  KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`),
  SHARD KEY (`role_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
