/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `postings_tc1` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all columns',
  `dossier_id` bigint unsigned DEFAULT '0',
  `app_id` bigint unsigned DEFAULT NULL,
  `conso_group_id` bigint unsigned DEFAULT NULL,
  `original_conso_group_id` bigint unsigned DEFAULT NULL,
  `conso_period_id` bigint unsigned DEFAULT NULL,
  `original_journal_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'accounting',
  `conso_journal_extref` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `cta_extref` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_ic_elimination` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_hash` (`hash`),
  KEY `index_table_column_96` (`dossier_id`),
  KEY `index_table_column_98` (`app_id`),
  KEY `index_table_column_99` (`conso_group_id`),
  KEY `index_table_column_650` (`original_conso_group_id`),
  KEY `index_table_column_100` (`conso_period_id`),
  KEY `index_table_column_239` (`original_journal_extref`),
  KEY `index_table_column_263` (`conso_journal_extref`),
  KEY `index_table_column_186` (`cta_extref`),
  KEY `index_table_column_187` (`is_ic_elimination`),
  CONSTRAINT `postings_tc1_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7611 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
