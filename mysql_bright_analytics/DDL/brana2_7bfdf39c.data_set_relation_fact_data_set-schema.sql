/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `data_set_relation_fact_data_set` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `data_set_relation_id` bigint unsigned NOT NULL,
  `fact_data_set_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `data_set_relation_id_fact_data_set_id` (`data_set_relation_id`,`fact_data_set_id`),
  KEY `data_set_relation_fact_data_set_fact_data_set_id_foreign` (`fact_data_set_id`),
  CONSTRAINT `data_set_relation_fact_data_set_data_set_relation_id_foreign` FOREIGN KEY (`data_set_relation_id`) REFERENCES `data_set_relations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `data_set_relation_fact_data_set_fact_data_set_id_foreign` FOREIGN KEY (`fact_data_set_id`) REFERENCES `data_sets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
