-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.x_cluster_16f856b420d00f8e1f0d7c9c520c061f-schema.sql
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
CREATE TABLE `x_cluster_16f856b420d00f8e1f0d7c9c520c061f` (
  `hash` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `dossier_id` bigint unsigned DEFAULT NULL,
  `currency_code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_1_tc_3` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_2_tc_5` bigint unsigned DEFAULT '0' COMMENT 'Auto Increment',
  `ds_3_tc_649` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_6_tc_23` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_7_tc_28` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `dl_1` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_4` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_26` bigint unsigned DEFAULT '0' COMMENT 'Auto Increment',
  `dl_27` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_28` bigint unsigned DEFAULT '0',
  PRIMARY KEY (`dossier_id`)  KEY `x_cluster_16f856b420d00f8e1f0d7c9c520c061f_ds_1_tc_3_index` (`ds_1_tc_3`),
  KEY `x_cluster_16f856b420d00f8e1f0d7c9c520c061f_ds_2_tc_5_index` (`ds_2_tc_5`),
  KEY `x_cluster_16f856b420d00f8e1f0d7c9c520c061f_ds_3_tc_649_index` (`ds_3_tc_649`),
  KEY `x_cluster_16f856b420d00f8e1f0d7c9c520c061f_ds_6_tc_23_index` (`ds_6_tc_23`),
  KEY `x_cluster_16f856b420d00f8e1f0d7c9c520c061f_ds_7_tc_28_index` (`ds_7_tc_28`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
