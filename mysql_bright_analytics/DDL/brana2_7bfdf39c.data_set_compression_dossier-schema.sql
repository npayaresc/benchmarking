/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_set_compression_dossier` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_compression_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  `is_full_process_required` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `data_set_compression_id_dossier_id` (`data_set_compression_id`,`dossier_id`),
  KEY `data_set_compression_dossier_dossier_id_foreign` (`dossier_id`),
  CONSTRAINT `data_set_compression_dossier_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_set_compression_id_foreign` FOREIGN KEY (`data_set_compression_id`) REFERENCES `data_set_compressions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1595 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
