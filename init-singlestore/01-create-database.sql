-- SingleStore Database Creation with Optimizations
-- SingleStore specific configurations for TPC benchmarks

-- Create database with SingleStore-specific settings
CREATE DATABASE IF NOT EXISTS benchmark_db;
USE benchmark_db;

-- Set database-level optimizations
SET GLOBAL default_partitions_per_leaf = 4;
SET GLOBAL columnstore_window_size = 33554432;  -- 32MB for better batch inserts

-- Create user if not exists (SingleStore compatible syntax)
-- Note: SingleStore uses same MySQL protocol for users
GRANT ALL PRIVILEGES ON benchmark_db.* TO 'benchmark_user'@'%' IDENTIFIED BY 'benchmark_pass';
FLUSH PRIVILEGES;