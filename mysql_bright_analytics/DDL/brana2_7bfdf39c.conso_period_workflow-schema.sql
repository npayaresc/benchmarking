/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `conso_period_workflow` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `app_id` bigint unsigned NOT NULL,
  `conso_period_id` bigint unsigned NOT NULL,
  `conso_group_id` bigint unsigned DEFAULT NULL,
  `workflow_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_id_conso_period_id_conso_group_id_workflow_id` (`app_id`,`conso_period_id`,`conso_group_id`,`workflow_id`),
  KEY `conso_period_workflow_conso_period_id_foreign` (`conso_period_id`),
  KEY `conso_period_workflow_conso_group_id_foreign` (`conso_group_id`),
  KEY `conso_period_workflow_workflow_id_foreign` (`workflow_id`),
  CONSTRAINT `conso_period_workflow_app_id_foreign` FOREIGN KEY (`app_id`) REFERENCES `apps` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_period_workflow_conso_group_id_foreign` FOREIGN KEY (`conso_group_id`) REFERENCES `conso_groups` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_period_workflow_conso_period_id_foreign` FOREIGN KEY (`conso_period_id`) REFERENCES `conso_periods` (`id`) ON DELETE CASCADE,
  CONSTRAINT `conso_period_workflow_workflow_id_foreign` FOREIGN KEY (`workflow_id`) REFERENCES `workflows` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
