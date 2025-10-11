/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `gl_account_tag_gl_account_template_line` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `gl_account_tag_id` bigint unsigned NOT NULL,
  `gl_account_template_line_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `gl_account_tag_id_fk` (`gl_account_tag_id`),
  KEY `gl_account_template_line_id_fk` (`gl_account_template_line_id`),
  CONSTRAINT `gl_account_tag_id_fk` FOREIGN KEY (`gl_account_tag_id`) REFERENCES `gl_account_tags` (`id`) ON DELETE CASCADE,
  CONSTRAINT `gl_account_template_line_id_fk` FOREIGN KEY (`gl_account_template_line_id`) REFERENCES `gl_account_template_lines` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
