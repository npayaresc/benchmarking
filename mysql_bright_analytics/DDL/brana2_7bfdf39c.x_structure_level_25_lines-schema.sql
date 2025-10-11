/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `x_structure_level_25_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `parent_id` bigint unsigned DEFAULT NULL,
  `ratio_id` bigint unsigned DEFAULT NULL,
  `name` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sorting` int unsigned DEFAULT NULL,
  `is_extra` tinyint(1) DEFAULT NULL,
  `is_budget` tinyint(1) NOT NULL DEFAULT '0',
  `is_drill_down_restriction_enabled` tinyint(1) NOT NULL DEFAULT '0',
  `is_conso` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `structure_line_id` (`structure_line_id`),
  KEY `sorting` (`sorting`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
