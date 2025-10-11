/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `x_cluster_bfa048a72ad722862119405831caae93` (
  `hash` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `dossier_id` bigint unsigned DEFAULT NULL,
  `currency_code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `ds_2_tc_5` bigint unsigned DEFAULT '0' COMMENT 'Auto Increment',
  `ds_24_tc_190` bigint unsigned DEFAULT '0' COMMENT 'Auto Increment',
  `ds_25_tc_208` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Is payment date before today',
  `dl_1` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_4` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_26` bigint unsigned DEFAULT '0' COMMENT 'Auto Increment',
  `dl_27` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `dl_28` bigint unsigned DEFAULT '0',
  UNIQUE KEY `unique` (`hash`),
  KEY `x_cluster_bfa048a72ad722862119405831caae93_dossier_id_index` (`dossier_id`),
  KEY `x_cluster_bfa048a72ad722862119405831caae93_ds_2_tc_5_index` (`ds_2_tc_5`),
  KEY `x_cluster_bfa048a72ad722862119405831caae93_ds_24_tc_190_index` (`ds_24_tc_190`),
  KEY `x_cluster_bfa048a72ad722862119405831caae93_ds_25_tc_208_index` (`ds_25_tc_208`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
