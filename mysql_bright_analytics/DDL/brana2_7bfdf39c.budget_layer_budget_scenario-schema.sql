/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `budget_layer_budget_scenario` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `budget_layer_id` bigint unsigned NOT NULL,
  `budget_scenario_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `budget_layer_id_budget_scenario_id` (`budget_layer_id`,`budget_scenario_id`),
  KEY `budget_layer_budget_scenario_budget_layer_id_foreign` (`budget_layer_id`),
  KEY `budget_layer_budget_scenario_budget_scenario_id_foreign` (`budget_scenario_id`),
  CONSTRAINT `budget_layer_budget_scenario_budget_layer_id_foreign` FOREIGN KEY (`budget_layer_id`) REFERENCES `budget_layers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `budget_layer_budget_scenario_budget_scenario_id_foreign` FOREIGN KEY (`budget_scenario_id`) REFERENCES `budget_scenarios` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=307 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
