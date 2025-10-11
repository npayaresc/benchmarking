/*!40101 SET NAMES binary*/;
/*!40014 SET FOREIGN_KEY_CHECKS=0*/;

/*!40103 SET TIME_ZONE='+00:00' */;
CREATE TABLE `w_conso_ic_partners` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `app_id` bigint unsigned NOT NULL,
  `conso_group_id` bigint unsigned NOT NULL,
  `lowest_conso_group_id` bigint unsigned NOT NULL,
  `conso_period_id` bigint unsigned NOT NULL,
  `company_id` bigint unsigned NOT NULL,
  `partner_id` bigint unsigned NOT NULL,
  `company_conso_method` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `partner_conso_method` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `company_ic_elimination_percentage` decimal(20,4) NOT NULL,
  `partner_ic_elimination_percentage` decimal(20,4) NOT NULL,
  `lowest_ic_elimination_percentage` decimal(20,4) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_id_conso_period_id_conso_group_id_company_id_partner_id` (`app_id`,`conso_period_id`,`conso_group_id`,`company_id`,`partner_id`),
  KEY `company_id_partner_id` (`company_id`,`partner_id`),
  KEY `conso_group_id` (`conso_group_id`)
) ENGINE=InnoDB AUTO_INCREMENT=120133 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
