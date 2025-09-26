#!/usr/bin/env python3
"""
SingleStore Cloud Setup Script
Creates tables and populates data using environment configuration
"""

from cloud_connector import SingleStoreConnector
import sys

def setup_cloud_singlestore():
    """Setup SingleStore Cloud with tables and data"""

    print("=" * 60)
    print("SingleStore Cloud Setup")
    print("=" * 60)

    # Initialize cloud connector
    connector = SingleStoreConnector('cloud')

    # Test connection first
    if not connector.test_connection():
        print("❌ Failed to connect to cloud. Exiting.")
        return False

    print("\n" + "=" * 60)
    print("Step 1: Creating tables...")
    print("=" * 60)

    # Get connection
    conn = connector.get_connection()
    cursor = conn.cursor()

    try:
        # Drop all existing tables first (clean slate)
        cursor.execute("SHOW TABLES")
        tables = cursor.fetchall()
        if tables:
            print(f"Dropping {len(tables)} existing tables...")
            for table in tables:
                cursor.execute(f"DROP TABLE IF EXISTS {table[0]}")
            conn.commit()

        # Create tables using our existing table creation logic
        print("Creating OLTP tables (ROWSTORE)...")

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
            )""",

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
            )""",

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
            )""",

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
            )""",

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
            )""",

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
            )""",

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
            )""",

            # Stock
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
            )""",

            # New Orders
            """CREATE TABLE new_orders (
                no_w_id INT NOT NULL,
                no_d_id INT NOT NULL,
                no_o_id BIGINT NOT NULL,
                PRIMARY KEY (no_w_id, no_d_id, no_o_id),
                SHARD KEY (no_w_id, no_d_id),
                KEY idx_new_orders (no_w_id, no_d_id)
            )""",

            # Regions
            """CREATE TABLE regions (
                r_regionkey INT NOT NULL,
                r_name CHAR(25) NOT NULL,
                r_comment VARCHAR(152),
                PRIMARY KEY (r_regionkey),
                SHARD KEY (r_regionkey)
            )""",

            # Nations
            """CREATE TABLE nations (
                n_nationkey INT NOT NULL,
                n_name CHAR(25) NOT NULL,
                n_regionkey INT NOT NULL,
                n_comment VARCHAR(152),
                PRIMARY KEY (n_nationkey),
                SHARD KEY (n_nationkey),
                KEY idx_regionkey (n_regionkey)
            )""",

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
            )""",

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
            )""",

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
            )""",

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
                KEY idx_serial (dev_serial),
                KEY idx_type (dev_type_id),
                KEY idx_location (dev_location_id),
                KEY idx_status_lastseen (dev_status, dev_last_seen)
            )""",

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
            )"""
        ]

        # Create OLTP tables
        for i, table_sql in enumerate(oltp_tables):
            try:
                cursor.execute(table_sql)
                table_name = table_sql.split()[2]
                print(f"✓ Created {table_name}")
            except Exception as e:
                print(f"❌ Failed to create OLTP table {i+1}: {e}")

        # Create analytical tables
        print("\nCreating analytical tables (COLUMNSTORE)...")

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
                PRIMARY KEY (h_w_id, id),
                SHARD KEY (h_w_id),
                SORT KEY (h_date, h_w_id)
            )""",

            # Part Suppliers
            """CREATE TABLE part_suppliers (
                ps_partkey INT NOT NULL,
                ps_suppkey INT NOT NULL,
                ps_availqty INT NOT NULL,
                ps_supplycost DECIMAL(15,2) NOT NULL,
                ps_comment VARCHAR(199) NOT NULL,
                PRIMARY KEY (ps_partkey, ps_suppkey),
                SHARD KEY (ps_partkey),
                SORT KEY (ps_suppkey)
            )""",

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
                PRIMARY KEY (sd_device_id, sd_timestamp, sd_id),
                SHARD KEY (sd_device_id, sd_timestamp),
                SORT KEY (sd_timestamp, sd_device_id, sd_metric_type)
            )""",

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
                PRIMARY KEY (id),
                SHARD KEY (id),
                SORT KEY (timestamp, test_name)
            )""",

            # Batch Control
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
            )""",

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
                PRIMARY KEY (sc_batch_id, sc_id),
                SHARD KEY (sc_batch_id),
                KEY idx_batch_status (sc_batch_id, sc_record_status),
                KEY idx_customer_id (sc_customer_id)
            )"""
        ]

        # Create analytical tables
        for i, table_sql in enumerate(analytical_tables):
            try:
                cursor.execute(table_sql)
                table_name = table_sql.split()[2]
                print(f"✓ Created {table_name}")
            except Exception as e:
                print(f"❌ Failed to create analytical table {i+1}: {e}")

        conn.commit()

        # Verify tables
        cursor.execute("SHOW TABLES")
        tables = cursor.fetchall()
        print(f"\n✅ Total tables created: {len(tables)}")

        print("\n" + "=" * 60)
        print("Step 2: Populating tables with test data...")
        print("=" * 60)

        # Import and run data generation (reuse our existing script logic)
        import subprocess
        result = subprocess.run([
            'uv', 'run', 'python', '-c',
            f'''
from cloud_connector import SingleStoreConnector
from generate_singlestore_data import generate_singlestore_data
import os

# Override the connection to use cloud
def generate_cloud_data():
    connector = SingleStoreConnector("cloud")
    conn = connector.get_connection()

    # Import the existing data generation logic and modify it for cloud
    from generate_singlestore_data import fake, random, datetime, timedelta

    cursor = conn.cursor()

    # Regions data
    regions_data = [
        (1, "NORTH AMERICA", "lar deposits. blithely final packages cajole"),
        (2, "SOUTH AMERICA", "hily express accounts. even, final deposits haggle"),
        (3, "EUROPE", "ly final courts cajole furiously final excuse"),
        (4, "MIDDLE EAST", "uickly special accounts cajole carefully blithely"),
        (5, "ASIA", "ges. thinly even packs cajole")
    ]

    cursor.executemany("""
        INSERT INTO regions (r_regionkey, r_name, r_comment)
        VALUES (%s, %s, %s)
        ON DUPLICATE KEY UPDATE r_name = VALUES(r_name)
    """, regions_data)

    # Nations data
    nations_data = [
        (1, "UNITED STATES", 1, "y final packages. slow foxes cajole quickly"),
        (2, "CANADA", 1, "eas hang ironic, silent packages"),
        (3, "BRAZIL", 2, "y alongside of the pending deposits"),
        (4, "ARGENTINA", 2, "l foxes. pending, express pinto beans"),
        (5, "UNITED KINGDOM", 3, "ously. final, express gifts cajole"),
        (6, "FRANCE", 3, "refully. regular, ironic epitaphs"),
        (7, "GERMANY", 3, "l platelets. regular accounts"),
        (8, "SAUDI ARABIA", 4, "ts. silent requests haggle"),
        (9, "IRAN", 4, "efully alongside the slyly final"),
        (10, "CHINA", 5, "es. fluffily pending packages"),
        (11, "JAPAN", 5, "ously. final, express gifts"),
        (12, "INDIA", 5, "ess excuses cajole slyly")
    ]

    cursor.executemany("""
        INSERT INTO nations (n_nationkey, n_name, n_regionkey, n_comment)
        VALUES (%s, %s, %s, %s)
        ON DUPLICATE KEY UPDATE n_name = VALUES(n_name)
    """, nations_data)

    # Generate basic data for key tables
    print("Generating suppliers...")
    suppliers_data = []
    for i in range(50):
        suppliers_data.append((
            fake.company()[:25],
            fake.address()[:40],
            random.randint(1, 12),
            fake.phone_number()[:15],
            random.uniform(-999.99, 9999.99),
            fake.sentence(nb_words=10)[:101]
        ))
    cursor.executemany("""
        INSERT INTO suppliers (s_name, s_address, s_nationkey, s_phone, s_acctbal, s_comment)
        VALUES (%s, %s, %s, %s, %s, %s)
    """, suppliers_data)

    print("Generating users...")
    users_data = []
    for i in range(1000):
        users_data.append((fake.user_name()[:50], fake.email()[:100]))
    cursor.executemany("INSERT INTO users (username, email) VALUES (%s, %s)", users_data)

    print("Generating products...")
    products_data = []
    categories = ["Electronics", "Clothing", "Books", "Home", "Sports", "Toys"]
    for i in range(2000):
        products_data.append((
            fake.catch_phrase()[:100],
            fake.text(max_nb_chars=500),
            random.uniform(1.99, 999.99),
            random.randint(0, 1000),
            random.choice(categories)
        ))
    cursor.executemany("""
        INSERT INTO products (name, description, price, stock_quantity, category)
        VALUES (%s, %s, %s, %s, %s)
    """, products_data)

    conn.commit()
    cursor.close()
    conn.close()
    print("✅ Cloud data generation completed!")

generate_cloud_data()
            '''
        ], capture_output=True, text=True)

        if result.returncode == 0:
            print("✅ Data generation completed!")
        else:
            print(f"❌ Data generation failed: {result.stderr}")

        # Final verification
        cursor.execute("""
            SELECT
                TABLE_NAME,
                TABLE_ROWS,
                ENGINE
            FROM information_schema.TABLES
            WHERE TABLE_SCHEMA = 'benchmark_db'
            ORDER BY TABLE_ROWS DESC
        """)

        print(f"\n" + "=" * 60)
        print("CLOUD SETUP COMPLETED!")
        print("=" * 60)
        print("Tables with data:")
        for table_name, rows, engine in cursor.fetchall():
            if rows > 0:
                print(f"  {table_name:<25} {rows:>8} rows ({engine})")

        return True

    except Exception as e:
        print(f"❌ Setup failed: {e}")
        conn.rollback()
        return False
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    success = setup_cloud_singlestore()
    sys.exit(0 if success else 1)