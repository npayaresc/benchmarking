/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `x_cluster_bf6aafa0a479cbf17fa467ae0db593d4` (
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
  UNIQUE KEY `unique` (`hash`),
  KEY `x_cluster_bf6aafa0a479cbf17fa467ae0db593d4_dossier_id_index` (`dossier_id`),
  KEY `x_cluster_bf6aafa0a479cbf17fa467ae0db593d4_ds_2_tc_5_index` (`ds_2_tc_5`),
  KEY `x_cluster_bf6aafa0a479cbf17fa467ae0db593d4_ds_11_tc_50_index` (`ds_11_tc_50`),
  KEY `x_cluster_bf6aafa0a479cbf17fa467ae0db593d4_ds_11_tc_57_index` (`ds_11_tc_57`),
  KEY `x_cluster_bf6aafa0a479cbf17fa467ae0db593d4_ds_11_tc_61_index` (`ds_11_tc_61`),
  KEY `x_cluster_bf6aafa0a479cbf17fa467ae0db593d4_ds_12_tc_231_index` (`ds_12_tc_231`),
  KEY `x_cluster_bf6aafa0a479cbf17fa467ae0db593d4_ds_27_tc_259_index` (`ds_27_tc_259`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
