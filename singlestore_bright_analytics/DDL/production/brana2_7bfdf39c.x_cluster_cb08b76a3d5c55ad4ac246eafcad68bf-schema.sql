-- SingleStore DDL Migration (Production Version)
-- Source: brana2_7bfdf39c.x_cluster_cb08b76a3d5c55ad4ac246eafcad68bf-schema.sql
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
CREATE TABLE `x_cluster_cb08b76a3d5c55ad4ac246eafcad68bf` (
  `hash` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `dossier_id` bigint unsigned DEFAULT NULL,
  `currency_code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_2_tc_5` bigint unsigned DEFAULT '0' COMMENT 'Auto Increment',
  `ds_11_tc_50` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_11_tc_57` varchar(2) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'BE',
  `ds_11_tc_61` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_12_tc_231` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_27_tc_259` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `dl_1` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_4` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_26` bigint unsigned DEFAULT '0' COMMENT 'Auto Increment',
  `dl_27` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_28` bigint unsigned DEFAULT '0',
  PRIMARY KEY (`dossier_id`)  KEY `x_cluster_cb08b76a3d5c55ad4ac246eafcad68bf_ds_2_tc_5_index` (`ds_2_tc_5`),
  KEY `x_cluster_cb08b76a3d5c55ad4ac246eafcad68bf_ds_11_tc_50_index` (`ds_11_tc_50`),
  KEY `x_cluster_cb08b76a3d5c55ad4ac246eafcad68bf_ds_11_tc_57_index` (`ds_11_tc_57`),
  KEY `x_cluster_cb08b76a3d5c55ad4ac246eafcad68bf_ds_11_tc_61_index` (`ds_11_tc_61`),
  KEY `x_cluster_cb08b76a3d5c55ad4ac246eafcad68bf_ds_12_tc_231_index` (`ds_12_tc_231`),
  KEY `x_cluster_cb08b76a3d5c55ad4ac246eafcad68bf_ds_27_tc_259_index` (`ds_27_tc_259`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */

)  /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
