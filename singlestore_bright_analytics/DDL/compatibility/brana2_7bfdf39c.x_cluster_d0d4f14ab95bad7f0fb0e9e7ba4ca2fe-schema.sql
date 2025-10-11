-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe-schema.sql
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
CREATE TABLE `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe` (
  `hash` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `dossier_id` bigint unsigned DEFAULT NULL,
  `currency_code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_1_tc_3` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_2_tc_6` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_6_tc_23` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_7_tc_28` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_11_tc_50` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_11_tc_61` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_27_tc_259` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_28_tc_259` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_62_tc_3` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `dl_1` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_4` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_26` bigint unsigned DEFAULT '0' COMMENT 'Auto Increment',
  `dl_27` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_28` bigint unsigned DEFAULT '0',
  KEY `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe_ds_1_tc_3_index` (`ds_1_tc_3`),
  KEY `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe_ds_2_tc_6_index` (`ds_2_tc_6`),
  KEY `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe_ds_6_tc_23_index` (`ds_6_tc_23`),
  KEY `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe_ds_7_tc_28_index` (`ds_7_tc_28`),
  KEY `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe_ds_11_tc_50_index` (`ds_11_tc_50`),
  KEY `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe_ds_11_tc_61_index` (`ds_11_tc_61`),
  KEY `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe_ds_27_tc_259_index` (`ds_27_tc_259`),
  KEY `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe_ds_28_tc_259_index` (`ds_28_tc_259`),
  KEY `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe_ds_62_tc_3_index` (`ds_62_tc_3`)
,
  PRIMARY KEY (`dossier_id`),
  SHARD KEY (`dossier_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
