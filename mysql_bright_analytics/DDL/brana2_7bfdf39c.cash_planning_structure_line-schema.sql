/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `cash_planning_structure_line` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cash_planning_id` bigint unsigned NOT NULL,
  `structure_line_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cash_planning_id_structure_line_id` (`cash_planning_id`,`structure_line_id`),
  KEY `cash_planning_structure_line_cash_planning_id_foreign` (`cash_planning_id`),
  KEY `cash_planning_structure_line_structure_line_id_foreign` (`structure_line_id`),
  CONSTRAINT `cash_planning_structure_line_cash_planning_id_foreign` FOREIGN KEY (`cash_planning_id`) REFERENCES `cash_plannings` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cash_planning_structure_line_structure_line_id_foreign` FOREIGN KEY (`structure_line_id`) REFERENCES `structure_lines` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
