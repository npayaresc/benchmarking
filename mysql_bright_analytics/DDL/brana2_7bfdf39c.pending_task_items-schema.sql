/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `pending_task_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `pending_task_id` bigint unsigned NOT NULL,
  `item_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `item_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `pending_task_items_pending_task_id_foreign` (`pending_task_id`),
  CONSTRAINT `pending_task_items_pending_task_id_foreign` FOREIGN KEY (`pending_task_id`) REFERENCES `pending_tasks` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7585 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
