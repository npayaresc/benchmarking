-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.model_has_dimension_filters-schema.sql
-- Migrated from MySQL to SingleStore
--
-- Notes:
--   - Foreign keys are reference-only (not enforced)
--   - Storage engine chosen based on table usage pattern
-- Shard keys added for distributed performance
--   - Original partitioning converted to shard keys

--   - Original partitioning converted to shard keys

SET NAMES binary;
SET FOREIGN_KEY_CHECKS=0;

SET TIME_ZONE='+00:00' ;
CREATE TABLE `model_has_dimension_filters` (
  `dimension_filter_id` bigint unsigned NOT NULL,
  `model_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` int NOT NULL,
  KEY `dimension_filter_model_type_model_id_index` (`dimension_filter_id`,`model_type`,`model_id`),
  PRIMARY KEY (`model_type`, `dimension_filter_id`, `model_id`),
  SHARD KEY (`model_type`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
