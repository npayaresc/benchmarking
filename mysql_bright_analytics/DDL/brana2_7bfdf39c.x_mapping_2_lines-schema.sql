/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `x_mapping_2_lines` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `hash` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'md5 hash of all columns',
  `mapping_rule_id` bigint unsigned DEFAULT NULL,
  `structure_line_id` bigint unsigned DEFAULT NULL,
  `mapping_template_line_id` bigint unsigned DEFAULT NULL COMMENT 'The mapping template line that was used to automatically map this line.',
  `x_mapping_group_id` bigint unsigned DEFAULT NULL,
  `action` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `is_ignored` tinyint(1) NOT NULL DEFAULT '0',
  `is_overwritten` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Is mapped via detail, ignored when mapping via groups',
  `is_retained` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Will not be cleared even if unmapped.',
  `is_invalid` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'GL account statement is no longer valid, will be skipped.',
  `total` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `dimension_2` bigint unsigned DEFAULT NULL COMMENT 'Auto Increment',
  `dimension_label_3` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimension_label_4` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimension_4` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimension_label_6` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dimension_label_7` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_hash` (`hash`),
  KEY `index_dimensions` (`dimension_2`,`dimension_4`)
) ENGINE=InnoDB AUTO_INCREMENT=159479 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
