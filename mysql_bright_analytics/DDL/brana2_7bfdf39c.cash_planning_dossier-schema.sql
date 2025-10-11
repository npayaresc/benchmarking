/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `cash_planning_dossier` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cash_planning_id` bigint unsigned NOT NULL,
  `dossier_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cash_planning_id_dossier_id` (`cash_planning_id`,`dossier_id`),
  KEY `cash_planning_dossier_cash_planning_id_foreign` (`cash_planning_id`),
  KEY `cash_planning_dossier_dossier_id_foreign` (`dossier_id`),
  CONSTRAINT `cash_planning_dossier_cash_planning_id_foreign` FOREIGN KEY (`cash_planning_id`) REFERENCES `cash_plannings` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cash_planning_dossier_dossier_id_foreign` FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=68 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
