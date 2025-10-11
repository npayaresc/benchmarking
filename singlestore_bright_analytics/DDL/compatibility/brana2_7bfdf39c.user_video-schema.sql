-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c.user_video-schema.sql
-- Migrated from MySQL to SingleStore
--
-- Notes:
--   - Foreign keys are reference-only (not enforced)
--   - Storage engine chosen based on table usage pattern
-- Shard keys added for distributed performance
--   - Original partitioning converted to shard keys

--   - Original partitioning converted to shard keys

SET NAMES binary;
SET FOREIGN_KEY_CHECKS=0;

SET TIME_ZONE='+00:00' ;
CREATE TABLE `user_video` (
  `user_id` int unsigned NOT NULL,
  `video_id` bigint unsigned NOT NULL,
  `current_time` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `current_percentage` decimal(20,4) NOT NULL DEFAULT '0.0000',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  KEY `user_video_user_id_foreign` (`user_id`),
  KEY `user_video_video_id_foreign` (`video_id`),
  PRIMARY KEY (`user_id`, `video_id`),
  SHARD KEY (`user_id`) /* Added for distributed performance */
) /* ENGINE=InnoDB */ -- Converted to ROWSTORE ROWSTORE DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
