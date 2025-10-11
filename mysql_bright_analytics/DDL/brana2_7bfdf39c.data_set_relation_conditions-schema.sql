/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_set_relation_conditions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_relation_id` bigint unsigned NOT NULL,
  `left_table_column_id` bigint unsigned NOT NULL,
  `right_table_column_id` bigint unsigned NOT NULL,
  `sorting` smallint unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `data_set_relation_conditions_data_set_relation_id_foreign` (`data_set_relation_id`),
  KEY `data_set_relation_conditions_left_table_column_id_foreign` (`left_table_column_id`),
  KEY `data_set_relation_conditions_right_table_column_id_foreign` (`right_table_column_id`),
  CONSTRAINT `data_set_relation_conditions_data_set_relation_id_foreign` FOREIGN KEY (`data_set_relation_id`) REFERENCES `data_set_relations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_set_relation_conditions_left_table_column_id_foreign` FOREIGN KEY (`left_table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_set_relation_conditions_right_table_column_id_foreign` FOREIGN KEY (`right_table_column_id`) REFERENCES `table_columns` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=109 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
