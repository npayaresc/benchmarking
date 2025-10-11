/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `x_cluster_300cfc690dcd9d0d9f5ea747b277441c` (
  `hash` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `dossier_id` bigint unsigned DEFAULT NULL,
  `currency_code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_1_tc_3` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_2_tc_5` bigint unsigned DEFAULT '0' COMMENT 'Auto Increment',
  `ds_6_tc_23` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_7_tc_28` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_9_tc_37` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_9_tc_645` varchar(48) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_9_tc_646` varchar(48) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_9_tc_647` varchar(48) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_9_tc_648` varchar(48) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `dl_1` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_4` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_26` bigint unsigned DEFAULT '0' COMMENT 'Auto Increment',
  `dl_27` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_28` bigint unsigned DEFAULT '0',
  UNIQUE KEY `unique` (`hash`),
  KEY `x_cluster_300cfc690dcd9d0d9f5ea747b277441c_dossier_id_index` (`dossier_id`),
  KEY `x_cluster_300cfc690dcd9d0d9f5ea747b277441c_ds_1_tc_3_index` (`ds_1_tc_3`),
  KEY `x_cluster_300cfc690dcd9d0d9f5ea747b277441c_ds_2_tc_5_index` (`ds_2_tc_5`),
  KEY `x_cluster_300cfc690dcd9d0d9f5ea747b277441c_ds_6_tc_23_index` (`ds_6_tc_23`),
  KEY `x_cluster_300cfc690dcd9d0d9f5ea747b277441c_ds_7_tc_28_index` (`ds_7_tc_28`),
  KEY `x_cluster_300cfc690dcd9d0d9f5ea747b277441c_ds_9_tc_37_index` (`ds_9_tc_37`),
  KEY `x_cluster_300cfc690dcd9d0d9f5ea747b277441c_ds_9_tc_645_index` (`ds_9_tc_645`),
  KEY `x_cluster_300cfc690dcd9d0d9f5ea747b277441c_ds_9_tc_646_index` (`ds_9_tc_646`),
  KEY `x_cluster_300cfc690dcd9d0d9f5ea747b277441c_ds_9_tc_647_index` (`ds_9_tc_647`),
  KEY `x_cluster_300cfc690dcd9d0d9f5ea747b277441c_ds_9_tc_648_index` (`ds_9_tc_648`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
