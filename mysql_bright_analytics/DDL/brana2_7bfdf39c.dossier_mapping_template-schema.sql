/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `dossier_mapping_template` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dossier_id` bigint unsigned NOT NULL,
  `mapping_template_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `dossier_mapping_template_dossier_id_mapping_template_id_unique` (`dossier_id`,`mapping_template_id`),
  KEY `dossier_mapping_template_mapping_template_id_foreign` (`mapping_template_id`),
  CONSTRAINT `dossier_mapping_template_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `dossier_mapping_template_mapping_template_id_foreign` FOREIGN KEY (`mapping_template_id`) REFERENCES `mapping_templates` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
