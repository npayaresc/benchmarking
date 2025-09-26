#!/usr/bin/env python3
"""
Direct SingleStore table creation script
Creates all required tables with proper SingleStore syntax
"""

import singlestoredb as s2

def create_singlestore_tables():
    """Create all tables for SingleStore TPC benchmark"""

    print("Creating SingleStore tables...")

    conn = s2.connect(
        host='localhost',
        port=3306,
        database='benchmark_db',
        user='root',
        password='root'
    )
    cursor = conn.cursor()

    # Drop existing tables if they exist
    drop_tables = [
        "staging_customer", "batch_control", "benchmark_logs", "sensor_data",
        "part_suppliers", "history", "device_events", "devices", "locations",
        "device_types", "suppliers", "nations", "regions", "new_orders",
        "stock", "customers", "districts", "warehouses", "order_items",
        "orders", "products", "users"
    ]

    for table in drop_tables:
        try:
            cursor.execute(f"DROP TABLE IF EXISTS {table}")
        except:
            pass

    conn.commit()

    # OLTP Tables (ROWSTORE)
    oltp_tables = [
        # Users
        """CREATE TABLE users (
            id INT NOT NULL AUTO_INCREMENT,
            username VARCHAR(50) NOT NULL,
            email VARCHAR(100),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            SHARD KEY (id),
            KEY idx_username (username)
        ) ENGINE=ROWSTORE""",

        # Products
        """CREATE TABLE products (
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
        ) ENGINE=ROWSTORE""",

        # Orders
        """CREATE TABLE orders (
            id BIGINT NOT NULL AUTO_INCREMENT,
            user_id INT NOT NULL,
            order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            status VARCHAR(20) DEFAULT 'pending',
            total_amount DECIMAL(10,2),
            PRIMARY KEY (user_id, id),
            SHARD KEY (user_id),
            KEY idx_user_id (user_id),
            KEY idx_status (status),
            KEY idx_order_date (order_date)
        ) ENGINE=ROWSTORE""",

        # Order Items
        """CREATE TABLE order_items (
            id BIGINT NOT NULL AUTO_INCREMENT,
            order_id BIGINT NOT NULL,
            product_id INT NOT NULL,
            quantity INT NOT NULL,
            price DECIMAL(10,2) NOT NULL,
            PRIMARY KEY (order_id, id),
            SHARD KEY (order_id),
            KEY idx_order_id (order_id),
            KEY idx_product_id (product_id)
        ) ENGINE=ROWSTORE""",

        # Warehouses
        """CREATE TABLE warehouses (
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
        ) ENGINE=ROWSTORE""",

        # Districts
        """CREATE TABLE districts (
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
            PRIMARY KEY (warehouse_id, id),
            SHARD KEY (warehouse_id),
            KEY idx_warehouse (warehouse_id)
        ) ENGINE=ROWSTORE""",

        # Customers
        """CREATE TABLE customers (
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
            PRIMARY KEY (c_w_id, c_d_id, id),
            SHARD KEY (c_w_id, c_d_id),
            KEY idx_customer_last (c_last)
        ) ENGINE=ROWSTORE""",

        # Stock - Removed conflicting UNIQUE KEY
        """CREATE TABLE stock (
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
            PRIMARY KEY (s_w_id, s_i_id),
            SHARD KEY (s_w_id, s_i_id)
        ) ENGINE=ROWSTORE""",

        # New Orders
        """CREATE TABLE new_orders (
            no_w_id INT NOT NULL,
            no_d_id INT NOT NULL,
            no_o_id BIGINT NOT NULL,
            PRIMARY KEY (no_w_id, no_d_id, no_o_id),
            SHARD KEY (no_w_id, no_d_id),
            KEY idx_new_orders (no_w_id, no_d_id)
        ) ENGINE=ROWSTORE""",

        # Regions
        """CREATE TABLE regions (
            r_regionkey INT NOT NULL,
            r_name CHAR(25) NOT NULL,
            r_comment VARCHAR(152),
            PRIMARY KEY (r_regionkey),
            SHARD KEY (r_regionkey)
        ) ENGINE=ROWSTORE""",

        # Nations
        """CREATE TABLE nations (
            n_nationkey INT NOT NULL,
            n_name CHAR(25) NOT NULL,
            n_regionkey INT NOT NULL,
            n_comment VARCHAR(152),
            PRIMARY KEY (n_nationkey),
            SHARD KEY (n_nationkey),
            KEY idx_regionkey (n_regionkey)
        ) ENGINE=ROWSTORE""",

        # Suppliers
        """CREATE TABLE suppliers (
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
        ) ENGINE=ROWSTORE""",

        # Device Types
        """CREATE TABLE device_types (
            dt_id INT NOT NULL AUTO_INCREMENT,
            dt_name VARCHAR(50) NOT NULL,
            dt_manufacturer VARCHAR(50),
            dt_model VARCHAR(50),
            dt_category VARCHAR(30),
            dt_power_consumption DECIMAL(8,3),
            dt_data_rate INT,
            dt_range_meters INT,
            dt_accuracy_percent DECIMAL(5,2),
            dt_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (dt_id),
            SHARD KEY (dt_id),
            KEY idx_category (dt_category)
        ) ENGINE=ROWSTORE""",

        # Locations
        """CREATE TABLE locations (
            loc_id INT NOT NULL AUTO_INCREMENT,
            loc_parent_id INT,
            loc_name VARCHAR(100) NOT NULL,
            loc_type VARCHAR(20) NOT NULL,
            loc_address VARCHAR(200),
            loc_city VARCHAR(50),
            loc_state VARCHAR(50),
            loc_country VARCHAR(50),
            loc_latitude DECIMAL(10,8),
            loc_longitude DECIMAL(11,8),
            loc_area_sqm DECIMAL(10,2),
            loc_capacity INT,
            loc_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (loc_id),
            SHARD KEY (loc_id),
            KEY idx_parent (loc_parent_id),
            KEY idx_type (loc_type)
        ) ENGINE=ROWSTORE""",

        # Devices
        """CREATE TABLE devices (
            dev_id BIGINT NOT NULL AUTO_INCREMENT,
            dev_serial VARCHAR(50) NOT NULL,
            dev_type_id INT NOT NULL,
            dev_location_id INT NOT NULL,
            dev_name VARCHAR(100),
            dev_status VARCHAR(20) DEFAULT 'active',
            dev_firmware_version VARCHAR(20),
            dev_last_seen TIMESTAMP,
            dev_battery_level DECIMAL(5,2),
            dev_network_id VARCHAR(50),
            dev_installed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            dev_warranty_expires DATE,
            PRIMARY KEY (dev_id),
            SHARD KEY (dev_id),
            UNIQUE KEY uk_serial (dev_serial),
            KEY idx_type (dev_type_id),
            KEY idx_location (dev_location_id),
            KEY idx_status_lastseen (dev_status, dev_last_seen)
        ) ENGINE=ROWSTORE""",

        # Devices - Fixed without conflicting UNIQUE KEY
        """CREATE TABLE devices (
            dev_id BIGINT NOT NULL AUTO_INCREMENT,
            dev_serial VARCHAR(50) NOT NULL,
            dev_type_id INT NOT NULL,
            dev_location_id INT NOT NULL,
            dev_name VARCHAR(100),
            dev_status VARCHAR(20) DEFAULT 'active',
            dev_firmware_version VARCHAR(20),
            dev_last_seen TIMESTAMP,
            dev_battery_level DECIMAL(5,2),
            dev_network_id VARCHAR(50),
            dev_installed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            dev_warranty_expires DATE,
            PRIMARY KEY (dev_id),
            SHARD KEY (dev_id),
            KEY idx_serial (dev_serial),
            KEY idx_type (dev_type_id),
            KEY idx_location (dev_location_id),
            KEY idx_status_lastseen (dev_status, dev_last_seen)
        ) ENGINE=ROWSTORE""",

        # Stock - Fixed without conflicting UNIQUE KEY
        """CREATE TABLE stock (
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
            PRIMARY KEY (s_w_id, s_i_id),
            SHARD KEY (s_w_id, s_i_id)
        ) ENGINE=ROWSTORE""",

        # Device Events
        """CREATE TABLE device_events (
            de_id BIGINT NOT NULL AUTO_INCREMENT,
            de_device_id BIGINT NOT NULL,
            de_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            de_event_type VARCHAR(50) NOT NULL,
            de_severity VARCHAR(10) DEFAULT 'medium',
            de_message TEXT,
            de_resolved BOOLEAN DEFAULT FALSE,
            de_resolved_at TIMESTAMP NULL,
            de_resolved_by VARCHAR(50),
            PRIMARY KEY (de_device_id, de_id),
            SHARD KEY (de_device_id),
            KEY idx_severity_unresolved (de_severity, de_resolved)
        ) ENGINE=ROWSTORE"""
    ]

    # Analytical Tables (COLUMNSTORE)
    analytical_tables = [
        # History
        """CREATE TABLE history (
            id BIGINT NOT NULL AUTO_INCREMENT,
            h_c_id INT,
            h_c_d_id INT,
            h_c_w_id INT,
            h_d_id INT,
            h_w_id INT,
            h_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            h_amount DECIMAL(6,2),
            h_data VARCHAR(24),
            SHARD KEY (h_w_id),
            KEY (id)
        ) ENGINE=COLUMNSTORE""",

        # Part Suppliers
        """CREATE TABLE part_suppliers (
            ps_partkey INT NOT NULL,
            ps_suppkey INT NOT NULL,
            ps_availqty INT NOT NULL,
            ps_supplycost DECIMAL(15,2) NOT NULL,
            ps_comment VARCHAR(199) NOT NULL,
            SHARD KEY (ps_partkey),
            KEY (ps_partkey, ps_suppkey)
        ) ENGINE=COLUMNSTORE""",

        # Sensor Data
        """CREATE TABLE sensor_data (
            sd_id BIGINT NOT NULL AUTO_INCREMENT,
            sd_device_id BIGINT NOT NULL,
            sd_timestamp TIMESTAMP(6) NOT NULL,
            sd_metric_type VARCHAR(30) NOT NULL,
            sd_value DECIMAL(15,6) NOT NULL,
            sd_unit VARCHAR(10),
            sd_quality VARCHAR(10) DEFAULT 'good',
            sd_batch_id VARCHAR(50),
            sd_edge_processed BOOLEAN DEFAULT FALSE,
            SHARD KEY (sd_device_id),
            KEY (sd_id),
            KEY idx_device_time (sd_device_id, sd_timestamp),
            KEY idx_metric_time (sd_metric_type, sd_timestamp)
        ) ENGINE=COLUMNSTORE""",

        # Benchmark Logs
        """CREATE TABLE benchmark_logs (
            id BIGINT NOT NULL AUTO_INCREMENT,
            test_name VARCHAR(50),
            operation VARCHAR(50),
            duration_ms DECIMAL(10,3),
            timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            thread_id INT,
            success BOOLEAN DEFAULT TRUE,
            error_message TEXT,
            SHARD KEY (id),
            KEY (id)
        ) ENGINE=COLUMNSTORE""",

        # Batch Control - Removed conflicting UNIQUE KEY
        """CREATE TABLE batch_control (
            bc_id INT NOT NULL AUTO_INCREMENT,
            bc_batch_number INT NOT NULL,
            bc_batch_date DATE NOT NULL,
            bc_status VARCHAR(20) DEFAULT 'RUNNING',
            bc_start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            bc_end_time TIMESTAMP NULL,
            bc_records_processed INT DEFAULT 0,
            bc_records_rejected INT DEFAULT 0,
            bc_phase VARCHAR(20) DEFAULT 'EXTRACT',
            PRIMARY KEY (bc_id),
            SHARD KEY (bc_id),
            KEY idx_batch_number (bc_batch_number),
            KEY idx_status_date (bc_status, bc_batch_date)
        ) ENGINE=COLUMNSTORE""",

        # Staging Customer
        """CREATE TABLE staging_customer (
            sc_id BIGINT NOT NULL AUTO_INCREMENT,
            sc_batch_id INT NOT NULL,
            sc_customer_id VARCHAR(20),
            sc_tax_id VARCHAR(20),
            sc_first_name VARCHAR(50),
            sc_last_name VARCHAR(50),
            sc_middle_initial CHAR(1),
            sc_gender CHAR(1),
            sc_tier TINYINT,
            sc_dob DATE,
            sc_address_line1 VARCHAR(100),
            sc_address_line2 VARCHAR(100),
            sc_postal_code VARCHAR(12),
            sc_city VARCHAR(50),
            sc_state_province VARCHAR(50),
            sc_country VARCHAR(50),
            sc_phone_1 VARCHAR(20),
            sc_phone_2 VARCHAR(20),
            sc_phone_3 VARCHAR(20),
            sc_email_1 VARCHAR(100),
            sc_email_2 VARCHAR(100),
            sc_national_tax_rate DECIMAL(6,5),
            sc_local_tax_rate DECIMAL(6,5),
            sc_agent_id VARCHAR(30),
            sc_credit_rating INT,
            sc_net_worth INT,
            sc_marketing_nameplate VARCHAR(100),
            sc_action_type CHAR(9),
            sc_action_ts TIMESTAMP,
            sc_record_status VARCHAR(20) DEFAULT 'PENDING',
            sc_error_message VARCHAR(500),
            sc_processed_at TIMESTAMP,
            SHARD KEY (sc_batch_id),
            KEY (sc_id),
            KEY idx_customer_id (sc_customer_id)
        ) ENGINE=COLUMNSTORE"""
    ]

    # Create OLTP tables
    print("\nCreating OLTP tables (ROWSTORE)...")
    for i, table_sql in enumerate(oltp_tables):
        try:
            cursor.execute(table_sql)
            table_name = table_sql.split()[2]  # Get table name
            print(f"✓ Created {table_name}")
        except Exception as e:
            print(f"❌ Failed to create table {i+1}: {e}")

    # Create analytical tables
    print("\nCreating analytical tables (COLUMNSTORE)...")
    for i, table_sql in enumerate(analytical_tables):
        try:
            cursor.execute(table_sql)
            table_name = table_sql.split()[2]  # Get table name
            print(f"✓ Created {table_name}")
        except Exception as e:
            print(f"❌ Failed to create table {i+1}: {e}")

    conn.commit()

    # Verify tables
    cursor.execute("SHOW TABLES")
    tables = cursor.fetchall()
    print(f"\n✅ Total tables created: {len(tables)}")
    for table in sorted(tables):
        print(f"  - {table[0]}")

    cursor.close()
    conn.close()

    return True

if __name__ == "__main__":
    create_singlestore_tables()