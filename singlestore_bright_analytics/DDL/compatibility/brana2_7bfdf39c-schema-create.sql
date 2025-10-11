-- SingleStore DDL Migration (Compatibility Version)
-- Source: brana2_7bfdf39c-schema-create.sql
-- Migrated from MySQL to SingleStore
--
-- Notes:
--   - Foreign keys are reference-only (not enforced)
--   - Storage engine chosen based on table usage pattern
--   - Shard keys added for distributed performance
--   - Original partitioning converted to shard keys

CREATE DATABASE `brana2_7bfdf39c` DEFAULT CHARACTER SET utf8   ;
