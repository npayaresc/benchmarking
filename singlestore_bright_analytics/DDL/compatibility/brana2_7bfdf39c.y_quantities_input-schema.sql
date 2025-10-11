-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.y_quantities_input-schema.sql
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
CREATE TABLE `y_quantities_input` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_source_id` bigint unsigned DEFAULT NULL,
  `dossier_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `input_table_type_id` bigint unsigned DEFAULT '0',
  `date` date NOT NULL DEFAULT '2010-01-01',
  `value` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `input_table_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `period` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`dossier_id`, `id`),
  KEY `data_source_id_dossier_id` (`data_source_id`,`dossier_id`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE /* AUTO_INCREMENT=349 - SingleStore handles this in distributed mode */ ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
