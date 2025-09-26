-- SingleStore Optimized TPC-C and TPC-H Schema
-- Uses ROWSTORE for OLTP tables and COLUMNSTORE for analytical tables

USE benchmark_db;

-- =============================================
-- TPC-C OLTP Tables (ROWSTORE for transactional workloads)
-- =============================================

-- Users table (ROWSTORE - frequent updates)
CREATE TABLE IF NOT EXISTS users (
    id INT NOT NULL AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    SHARD KEY (id),
    KEY idx_username (username)
);

-- Products table (ROWSTORE - inventory updates)
CREATE TABLE IF NOT EXISTS products (
    id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    category VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    SHARD KEY (id),
    KEY idx_category (category),
    KEY idx_stock (stock_quantity)
) ROWSTORE;

-- Orders table (ROWSTORE - high insert rate)
CREATE TABLE IF NOT EXISTS orders (
    id BIGINT NOT NULL AUTO_INCREMENT,
    user_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'pending',
    total_amount DECIMAL(10,2),
    PRIMARY KEY (id),
    SHARD KEY (user_id),
    KEY idx_user_id (user_id),
    KEY idx_status (status),
    KEY idx_order_date (order_date)
) ROWSTORE;

-- Order Items table (ROWSTORE - linked to orders)
CREATE TABLE IF NOT EXISTS order_items (
    id BIGINT NOT NULL AUTO_INCREMENT,
    order_id BIGINT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id),
    SHARD KEY (order_id),
    KEY idx_order_id (order_id),
    KEY idx_product_id (product_id)
) ROWSTORE;

-- TPC-C Specific Tables

-- Warehouses (ROWSTORE - small reference table)
CREATE TABLE IF NOT EXISTS warehouses (
    id INT NOT NULL AUTO_INCREMENT,
    w_name VARCHAR(10),
    w_street_1 VARCHAR(20),
    w_street_2 VARCHAR(20),
    w_city VARCHAR(20),
    w_state CHAR(2),
    w_zip CHAR(9),
    w_tax DECIMAL(4,4),
    w_ytd DECIMAL(12,2),
    PRIMARY KEY (id),
    SHARD KEY (id)
) ROWSTORE;

-- Districts (ROWSTORE - small reference table)
CREATE TABLE IF NOT EXISTS districts (
    id INT NOT NULL AUTO_INCREMENT,
    warehouse_id INT NOT NULL,
    d_name VARCHAR(10),
    d_street_1 VARCHAR(20),
    d_street_2 VARCHAR(20),
    d_city VARCHAR(20),
    d_state CHAR(2),
    d_zip CHAR(9),
    d_tax DECIMAL(4,4),
    d_ytd DECIMAL(12,2),
    d_next_o_id INT,
    PRIMARY KEY (id),
    SHARD KEY (warehouse_id, id),
    KEY idx_warehouse (warehouse_id)
) ROWSTORE;

-- Customers (ROWSTORE - frequent lookups and updates)
CREATE TABLE IF NOT EXISTS customers (
    id BIGINT NOT NULL AUTO_INCREMENT,
    c_w_id INT NOT NULL,
    c_d_id INT NOT NULL,
    c_first VARCHAR(16),
    c_middle CHAR(2),
    c_last VARCHAR(16),
    c_street_1 VARCHAR(20),
    c_street_2 VARCHAR(20),
    c_city VARCHAR(20),
    c_state CHAR(2),
    c_zip CHAR(9),
    c_phone CHAR(16),
    c_since TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    c_credit CHAR(2),
    c_credit_lim DECIMAL(12,2),
    c_discount DECIMAL(4,4),
    c_balance DECIMAL(12,2),
    c_ytd_payment DECIMAL(12,2),
    c_payment_cnt INT,
    c_delivery_cnt INT,
    c_data TEXT,
    PRIMARY KEY (id),
    SHARD KEY (c_w_id, c_d_id, id),
    KEY idx_customer_wid (c_w_id, c_d_id),
    KEY idx_customer_last (c_last)
) ROWSTORE;

-- Stock (ROWSTORE - inventory tracking with updates)
CREATE TABLE IF NOT EXISTS stock (
    id BIGINT NOT NULL AUTO_INCREMENT,
    s_w_id INT NOT NULL,
    s_i_id INT NOT NULL,
    s_quantity INT,
    s_dist_01 CHAR(24),
    s_dist_02 CHAR(24),
    s_dist_03 CHAR(24),
    s_dist_04 CHAR(24),
    s_dist_05 CHAR(24),
    s_ytd DECIMAL(8,0),
    s_order_cnt INT,
    s_remote_cnt INT,
    s_data VARCHAR(50),
    PRIMARY KEY (id),
    SHARD KEY (s_w_id, s_i_id),
    UNIQUE KEY uk_stock (s_w_id, s_i_id)
) ROWSTORE;

-- New Orders (ROWSTORE - queue-like behavior)
CREATE TABLE IF NOT EXISTS new_orders (
    no_o_id BIGINT NOT NULL AUTO_INCREMENT,
    no_d_id INT NOT NULL,
    no_w_id INT NOT NULL,
    PRIMARY KEY (no_o_id),
    SHARD KEY (no_w_id, no_d_id),
    KEY idx_new_orders (no_w_id, no_d_id)
) ROWSTORE;

-- =============================================
-- TPC-H Analytical Tables (COLUMNSTORE for analytics)
-- =============================================

-- History table (COLUMNSTORE - append-only, analytical queries)
CREATE TABLE IF NOT EXISTS history (
    id BIGINT NOT NULL AUTO_INCREMENT,
    h_c_id INT,
    h_c_d_id INT,
    h_c_w_id INT,
    h_d_id INT,
    h_w_id INT,
    h_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    h_amount DECIMAL(6,2),
    h_data VARCHAR(24),
    PRIMARY KEY (id),
    SHARD KEY (h_w_id),
    KEY (h_date, h_w_id) USING CLUSTERED COLUMNSTORE
) COLUMNSTORE;

-- Regions (Reference table - ROWSTORE due to small size)
CREATE TABLE IF NOT EXISTS regions (
    r_regionkey INT NOT NULL,
    r_name CHAR(25) NOT NULL,
    r_comment VARCHAR(152),
    PRIMARY KEY (r_regionkey),
    SHARD KEY (r_regionkey)
) ROWSTORE;

-- Nations (Reference table - ROWSTORE due to small size)
CREATE TABLE IF NOT EXISTS nations (
    n_nationkey INT NOT NULL,
    n_name CHAR(25) NOT NULL,
    n_regionkey INT NOT NULL,
    n_comment VARCHAR(152),
    PRIMARY KEY (n_nationkey),
    SHARD KEY (n_nationkey),
    KEY idx_regionkey (n_regionkey)
) ROWSTORE;

-- Suppliers (ROWSTORE - moderate size, mixed workload)
CREATE TABLE IF NOT EXISTS suppliers (
    s_suppkey INT NOT NULL AUTO_INCREMENT,
    s_name CHAR(25) NOT NULL,
    s_address VARCHAR(40) NOT NULL,
    s_nationkey INT NOT NULL,
    s_phone CHAR(15) NOT NULL,
    s_acctbal DECIMAL(15,2) NOT NULL,
    s_comment VARCHAR(101) NOT NULL,
    PRIMARY KEY (s_suppkey),
    SHARD KEY (s_suppkey),
    KEY idx_nationkey (s_nationkey)
) ROWSTORE;

-- Part Suppliers (COLUMNSTORE - analytical join table)
CREATE TABLE IF NOT EXISTS part_suppliers (
    ps_partkey INT NOT NULL,
    ps_suppkey INT NOT NULL,
    ps_availqty INT NOT NULL,
    ps_supplycost DECIMAL(15,2) NOT NULL,
    ps_comment VARCHAR(199) NOT NULL,
    PRIMARY KEY (ps_partkey, ps_suppkey),
    SHARD KEY (ps_partkey),
    KEY (ps_suppkey) USING CLUSTERED COLUMNSTORE
) COLUMNSTORE;

-- Benchmark logs (COLUMNSTORE - append-only metrics)
CREATE TABLE IF NOT EXISTS benchmark_logs (
    id BIGINT NOT NULL AUTO_INCREMENT,
    test_name VARCHAR(50),
    operation VARCHAR(50),
    duration_ms DECIMAL(10,3),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    thread_id INT,
    success BOOLEAN DEFAULT TRUE,
    error_message TEXT,
    PRIMARY KEY (id),
    SHARD KEY (id),
    KEY (timestamp, test_name) USING CLUSTERED COLUMNSTORE
) COLUMNSTORE;