#!/usr/bin/env python3
"""
Complete Cloud TPC Setup
Creates ALL missing tables and populates ALL empty tables for comprehensive TPC benchmarking
"""

from cloud_connector import SingleStoreConnector
from faker import Faker
import random
from datetime import datetime, timedelta

fake = Faker()

def complete_cloud_setup():
    """Create missing tables and populate empty tables"""

    print("=" * 60)
    print("COMPLETE CLOUD TPC SETUP")
    print("=" * 60)

    connector = SingleStoreConnector('cloud')
    conn = connector.get_connection()
    cursor = conn.cursor()

    try:
        # 1. CREATE MISSING TABLES
        print("\n1. Creating missing tables...")

        missing_tables_sql = {
            'new_orders': """
                CREATE TABLE new_orders (
                    no_w_id INT NOT NULL,
                    no_d_id INT NOT NULL,
                    no_o_id BIGINT NOT NULL,
                    PRIMARY KEY (no_w_id, no_d_id, no_o_id),
                    SHARD KEY (no_w_id, no_d_id),
                    KEY idx_new_orders (no_w_id, no_d_id)
                )
            """,

            'part_suppliers': """
                CREATE TABLE part_suppliers (
                    ps_partkey INT NOT NULL,
                    ps_suppkey INT NOT NULL,
                    ps_availqty INT NOT NULL,
                    ps_supplycost DECIMAL(15,2) NOT NULL,
                    ps_comment VARCHAR(199) NOT NULL,
                    PRIMARY KEY (ps_partkey, ps_suppkey),
                    SHARD KEY (ps_partkey),
                    SORT KEY (ps_suppkey)
                )
            """,

            'history': """
                CREATE TABLE history (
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
                )
            """,

            'store': """
                CREATE TABLE store (
                    s_store_sk INT NOT NULL,
                    s_store_id VARCHAR(16) NOT NULL,
                    s_store_name VARCHAR(50),
                    s_company_id INT,
                    s_street_number VARCHAR(10),
                    s_street_name VARCHAR(60),
                    s_city VARCHAR(60),
                    s_county VARCHAR(30),
                    s_state VARCHAR(2),
                    s_zip VARCHAR(10),
                    PRIMARY KEY (s_store_sk),
                    SHARD KEY (s_store_sk)
                )
            """,

            'store_sales': """
                CREATE TABLE store_sales (
                    ss_sold_date_sk INT,
                    ss_sold_time_sk INT,
                    ss_item_sk INT NOT NULL,
                    ss_customer_sk INT,
                    ss_store_sk INT,
                    ss_quantity INT,
                    ss_sales_price DECIMAL(7,2),
                    ss_net_paid DECIMAL(7,2),
                    ss_net_profit DECIMAL(7,2),
                    SHARD KEY (ss_store_sk, ss_sold_date_sk),
                    SORT KEY (ss_sold_date_sk, ss_store_sk)
                )
            """,

            'item': """
                CREATE TABLE item (
                    i_item_sk INT NOT NULL,
                    i_item_id VARCHAR(16) NOT NULL,
                    i_brand VARCHAR(50),
                    i_category VARCHAR(50),
                    i_class VARCHAR(50),
                    i_current_price DECIMAL(7,2),
                    PRIMARY KEY (i_item_sk),
                    SHARD KEY (i_item_sk),
                    KEY idx_category (i_category)
                )
            """,

            'date_dim': """
                CREATE TABLE date_dim (
                    d_date_sk INT NOT NULL,
                    d_date_id VARCHAR(16) NOT NULL,
                    d_date DATE NOT NULL,
                    d_month INT,
                    d_year INT,
                    d_quarter INT,
                    PRIMARY KEY (d_date_sk),
                    SHARD KEY (d_date_sk),
                    KEY idx_date (d_date)
                )
            """,

            'customer_demographics': """
                CREATE TABLE customer_demographics (
                    cd_demo_sk INT NOT NULL,
                    cd_gender CHAR(1),
                    cd_marital_status CHAR(1),
                    cd_education_status VARCHAR(20),
                    cd_purchase_estimate INT,
                    cd_credit_rating VARCHAR(10),
                    PRIMARY KEY (cd_demo_sk),
                    SHARD KEY (cd_demo_sk)
                )
            """,

            'trade': """
                CREATE TABLE trade (
                    t_id BIGINT NOT NULL AUTO_INCREMENT,
                    t_dts TIMESTAMP NOT NULL,
                    t_st_id VARCHAR(4) NOT NULL,
                    t_tt_id VARCHAR(4) NOT NULL,
                    t_is_cash BOOLEAN NOT NULL,
                    t_s_symb VARCHAR(15) NOT NULL,
                    t_qty INT NOT NULL,
                    t_trade_price DECIMAL(8,2) NOT NULL,
                    t_ca_id BIGINT NOT NULL,
                    PRIMARY KEY (t_ca_id, t_id),
                    SHARD KEY (t_ca_id),
                    SORT KEY (t_dts, t_s_symb)
                )
            """,

            'customer_account': """
                CREATE TABLE customer_account (
                    ca_id BIGINT NOT NULL AUTO_INCREMENT,
                    ca_c_id INT NOT NULL,
                    ca_name VARCHAR(50),
                    ca_tax_st TINYINT NOT NULL,
                    ca_bal DECIMAL(12,2) NOT NULL,
                    PRIMARY KEY (ca_c_id, ca_id),
                    SHARD KEY (ca_c_id),
                    KEY idx_customer (ca_c_id)
                )
            """,

            'last_trade': """
                CREATE TABLE last_trade (
                    lt_s_symb VARCHAR(15) NOT NULL,
                    lt_dts TIMESTAMP NOT NULL,
                    lt_price DECIMAL(8,2) NOT NULL,
                    lt_open_price DECIMAL(8,2) NOT NULL,
                    lt_vol BIGINT NOT NULL,
                    PRIMARY KEY (lt_s_symb),
                    SHARD KEY (lt_s_symb)
                )
            """,

            'aggregated_metrics': """
                CREATE TABLE aggregated_metrics (
                    am_id BIGINT NOT NULL AUTO_INCREMENT,
                    am_device_id BIGINT NOT NULL,
                    am_metric_type VARCHAR(30) NOT NULL,
                    am_time_window VARCHAR(10) NOT NULL,
                    am_timestamp TIMESTAMP NOT NULL,
                    am_min_value DECIMAL(15,6),
                    am_max_value DECIMAL(15,6),
                    am_avg_value DECIMAL(15,6),
                    am_sum_value DECIMAL(15,6),
                    am_count INT,
                    am_stddev DECIMAL(15,6),
                    am_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                    PRIMARY KEY (am_device_id, am_timestamp, am_id),
                    SHARD KEY (am_device_id, am_timestamp),
                    SORT KEY (am_timestamp, am_device_id, am_metric_type)
                )
            """
        }

        # Create missing tables
        for table_name, sql in missing_tables_sql.items():
            try:
                cursor.execute(sql)
                print(f"✅ Created {table_name}")
            except Exception as e:
                print(f"❌ Failed to create {table_name}: {e}")

        conn.commit()

        # 2. POPULATE EMPTY TABLES
        print("\\n2. Populating empty tables with data...")

        # Populate products (if actually empty)
        cursor.execute("SELECT COUNT(*) FROM products")
        if cursor.fetchone()[0] == 0:
            print("Populating products...")
            products_data = []
            categories = ['Electronics', 'Clothing', 'Books', 'Home', 'Sports']
            for i in range(100):
                products_data.append((
                    f'Product {i+1}',
                    f'Description for product {i+1}',
                    random.uniform(10.0, 500.0),
                    random.randint(10, 500),
                    random.choice(categories)
                ))
            cursor.executemany("INSERT INTO products (name, description, price, stock_quantity, category) VALUES (%s, %s, %s, %s, %s)", products_data)
            print(f"✅ Added {len(products_data)} products")

        # Populate order_items
        cursor.execute("SELECT COUNT(*) FROM order_items")
        if cursor.fetchone()[0] == 0:
            print("Populating order_items...")
            cursor.execute("SELECT id, user_id FROM orders LIMIT 100")
            orders_list = cursor.fetchall()

            order_items_data = []
            for order_id, user_id in orders_list:
                num_items = random.randint(1, 3)
                for _ in range(num_items):
                    order_items_data.append((
                        order_id,
                        random.randint(1, 100),  # Simple product ID
                        random.randint(1, 5),
                        random.uniform(10.0, 100.0)
                    ))

            cursor.executemany("INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (%s, %s, %s, %s)", order_items_data)
            print(f"✅ Added {len(order_items_data)} order items")

        # Populate new_orders
        print("Populating new_orders...")
        new_orders_data = []
        for w_id in range(1, 6):
            for d_id in range(1, 4):
                for o_id in range(1, 6):
                    new_orders_data.append((w_id, d_id, 3000 + o_id))

        cursor.executemany("INSERT INTO new_orders (no_w_id, no_d_id, no_o_id) VALUES (%s, %s, %s)", new_orders_data)
        print(f"✅ Added {len(new_orders_data)} new orders")

        # Populate part_suppliers
        print("Populating part_suppliers...")
        ps_data = []
        for part_id in range(1, 21):
            for supp_id in range(1, 6):
                ps_data.append((
                    part_id,
                    supp_id,
                    random.randint(10, 1000),
                    random.uniform(1.0, 50.0),
                    fake.sentence()[:199]
                ))

        cursor.executemany("INSERT INTO part_suppliers (ps_partkey, ps_suppkey, ps_availqty, ps_supplycost, ps_comment) VALUES (%s, %s, %s, %s, %s)", ps_data)
        print(f"✅ Added {len(ps_data)} part supplier relationships")

        # Populate history
        print("Populating history...")
        history_data = []
        for w_id in range(1, 6):
            for _ in range(20):
                history_data.append((
                    random.randint(1, 15),  # customer_id
                    random.randint(1, 3),   # district_id
                    w_id,                   # warehouse_id
                    random.randint(1, 3),   # district_id
                    w_id,                   # warehouse_id
                    fake.date_time_this_year(),
                    random.uniform(10.0, 500.0),
                    fake.lexify(text='?' * 24)
                ))

        cursor.executemany("INSERT INTO history (h_c_id, h_c_d_id, h_c_w_id, h_d_id, h_w_id, h_date, h_amount, h_data) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)", history_data)
        print(f"✅ Added {len(history_data)} history records")

        # Populate TPC-DS tables
        print("Populating TPC-DS tables...")

        # Stores
        store_data = [(i+1, f'STORE{i+1:03d}', f'Store {i+1}', 1, f'{100+i}', f'Main St {i+1}', f'City{i+1}', f'County{i+1}', 'CA', f'{90000+i}') for i in range(5)]
        cursor.executemany("INSERT INTO store (s_store_sk, s_store_id, s_store_name, s_company_id, s_street_number, s_street_name, s_city, s_county, s_state, s_zip) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)", store_data)

        # Items
        item_data = [(i+1, f'ITEM{i+1:06d}', f'Brand{i+1}', f'Category{i%5+1}', f'Class{i%3+1}', random.uniform(1.0, 100.0)) for i in range(20)]
        cursor.executemany("INSERT INTO item (i_item_sk, i_item_id, i_brand, i_category, i_class, i_current_price) VALUES (%s, %s, %s, %s, %s, %s)", item_data)

        # Date dimension
        date_data = []
        base_date = datetime(2024, 1, 1)
        for i in range(365):
            current_date = base_date + timedelta(days=i)
            date_data.append((
                i+1,
                current_date.strftime('%Y%m%d'),
                current_date.date(),
                current_date.month,
                current_date.year,
                ((current_date.month - 1) // 3) + 1
            ))
        cursor.executemany("INSERT INTO date_dim (d_date_sk, d_date_id, d_date, d_month, d_year, d_quarter) VALUES (%s, %s, %s, %s, %s, %s)", date_data)

        # Customer demographics
        demo_data = [(i+1, random.choice(['M', 'F']), random.choice(['S', 'M', 'D']), random.choice(['High School', 'College', 'Graduate']), random.randint(1000, 50000), random.choice(['Good', 'Fair', 'Poor'])) for i in range(50)]
        cursor.executemany("INSERT INTO customer_demographics (cd_demo_sk, cd_gender, cd_marital_status, cd_education_status, cd_purchase_estimate, cd_credit_rating) VALUES (%s, %s, %s, %s, %s, %s)", demo_data)

        # Store sales
        sales_data = []
        for _ in range(200):
            sales_data.append((
                random.randint(1, 365),  # date_sk
                random.randint(1, 24),   # time_sk
                random.randint(1, 20),   # item_sk
                random.randint(1, 50),   # customer_sk
                random.randint(1, 5),    # store_sk
                random.randint(1, 10),   # quantity
                random.uniform(1.0, 100.0),  # sales_price
                random.uniform(1.0, 90.0),   # net_paid
                random.uniform(0.1, 20.0)    # net_profit
            ))
        cursor.executemany("INSERT INTO store_sales (ss_sold_date_sk, ss_sold_time_sk, ss_item_sk, ss_customer_sk, ss_store_sk, ss_quantity, ss_sales_price, ss_net_paid, ss_net_profit) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)", sales_data)

        print("✅ Populated all TPC-DS tables")

        # Populate TPC-E tables
        print("Populating TPC-E tables...")

        # Customer accounts
        ca_data = [(i+1, f'Account {i+1}', 1, random.uniform(1000.0, 50000.0)) for i in range(20)]
        cursor.executemany("INSERT INTO customer_account (ca_c_id, ca_name, ca_tax_st, ca_bal) VALUES (%s, %s, %s, %s)", ca_data)

        # Trades
        trade_data = []
        symbols = ['AAPL', 'GOOGL', 'MSFT', 'TSLA', 'AMZN']
        for i in range(100):
            trade_data.append((
                fake.date_time_this_year(),
                'ACTV',  # status
                'BUY',   # type
                True,    # is_cash
                random.choice(symbols),
                random.randint(1, 1000),
                random.uniform(10.0, 500.0),
                random.randint(1, 20)  # account_id
            ))
        cursor.executemany("INSERT INTO trade (t_dts, t_st_id, t_tt_id, t_is_cash, t_s_symb, t_qty, t_trade_price, t_ca_id) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)", trade_data)

        # Last trades
        lt_data = [(symbol, fake.date_time_this_month(), random.uniform(100.0, 300.0), random.uniform(90.0, 290.0), random.randint(1000, 100000)) for symbol in symbols]
        cursor.executemany("INSERT INTO last_trade (lt_s_symb, lt_dts, lt_price, lt_open_price, lt_vol) VALUES (%s, %s, %s, %s, %s)", lt_data)

        print("✅ Populated all TPC-E tables")

        # Populate IoT tables
        print("Populating IoT tables...")

        # Device types
        device_types_data = [
            ('Temperature Sensor', 'TempCorp', 'TC-2000', 'sensor', 0.5, 60, 100, 99.5),
            ('Humidity Sensor', 'HumidTech', 'HT-150', 'sensor', 0.3, 60, 50, 98.0),
            ('Pressure Sensor', 'PressTech', 'PT-300', 'sensor', 0.8, 30, 200, 99.0),
            ('Light Sensor', 'LuxCorp', 'LC-400', 'sensor', 0.2, 120, 10, 95.0),
            ('Motion Detector', 'MotionTech', 'MT-500', 'sensor', 1.0, 1, 20, 99.9)
        ]
        cursor.executemany("INSERT INTO device_types (dt_name, dt_manufacturer, dt_model, dt_category, dt_power_consumption, dt_data_rate, dt_range_meters, dt_accuracy_percent) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)", device_types_data)

        # Locations
        locations_data = [(None, f'Location {i+1}', 'room', f'Address {i+1}', f'City{i+1}', 'CA', 'USA', fake.latitude(), fake.longitude(), random.uniform(100.0, 1000.0), random.randint(10, 100)) for i in range(10)]
        cursor.executemany("INSERT INTO locations (loc_parent_id, loc_name, loc_type, loc_address, loc_city, loc_state, loc_country, loc_latitude, loc_longitude, loc_area_sqm, loc_capacity) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)", locations_data)

        # Get device type and location IDs
        cursor.execute("SELECT dt_id FROM device_types")
        dt_ids = [row[0] for row in cursor.fetchall()]
        cursor.execute("SELECT loc_id FROM locations")
        loc_ids = [row[0] for row in cursor.fetchall()]

        # Devices
        devices_data = []
        for i in range(20):
            devices_data.append((
                f'DEV{i+1:06d}',
                random.choice(dt_ids),
                random.choice(loc_ids),
                f'Device {i+1}',
                'active',
                f'v1.{i%10}',
                fake.date_time_this_month(),
                random.uniform(20.0, 100.0),
                f'NET_{i+1:04d}'
            ))
        cursor.executemany("INSERT INTO devices (dev_serial, dev_type_id, dev_location_id, dev_name, dev_status, dev_firmware_version, dev_last_seen, dev_battery_level, dev_network_id) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)", devices_data)

        # Get device IDs
        cursor.execute("SELECT dev_id FROM devices")
        dev_ids = [row[0] for row in cursor.fetchall()]

        # Sensor data
        sensor_data = []
        metrics = ['temperature', 'humidity', 'pressure', 'light']
        units = {'temperature': 'C', 'humidity': '%', 'pressure': 'Pa', 'light': 'lux'}

        for _ in range(500):
            metric = random.choice(metrics)
            if metric == 'temperature':
                value = random.uniform(18.0, 30.0)
            elif metric == 'humidity':
                value = random.uniform(30.0, 80.0)
            elif metric == 'pressure':
                value = random.uniform(980.0, 1020.0)
            else:
                value = random.uniform(0.0, 1000.0)

            sensor_data.append((
                random.choice(dev_ids),
                fake.date_time_this_month(),
                metric,
                value,
                units[metric],
                'good'
            ))

        cursor.executemany("INSERT INTO sensor_data (sd_device_id, sd_timestamp, sd_metric_type, sd_value, sd_unit, sd_quality) VALUES (%s, %s, %s, %s, %s, %s)", sensor_data)
        print("✅ Populated all IoT tables")

        # Populate DI tables
        print("Populating DI tables...")

        # Batch control
        batch_data = [(1001 + i, fake.date_between(start_date='-30d', end_date='today'), 'COMPLETED', random.randint(500, 2000), random.randint(0, 50), 'LOAD') for i in range(5)]
        cursor.executemany("INSERT INTO batch_control (bc_batch_number, bc_batch_date, bc_status, bc_records_processed, bc_records_rejected, bc_phase) VALUES (%s, %s, %s, %s, %s, %s)", batch_data)

        # Get batch IDs
        cursor.execute("SELECT bc_id FROM batch_control")
        batch_ids = [row[0] for row in cursor.fetchall()]

        # Staging customers
        staging_data = []
        for batch_id in batch_ids:
            for i in range(50):
                staging_data.append((
                    batch_id,
                    f'CUST{random.randint(100000, 999999)}',
                    fake.first_name()[:50],
                    fake.last_name()[:50],
                    random.choice(['M', 'F']),
                    random.randint(1, 5),
                    fake.date_of_birth(minimum_age=18, maximum_age=80),
                    'PROCESSED'
                ))

        cursor.executemany("INSERT INTO staging_customer (sc_batch_id, sc_customer_id, sc_first_name, sc_last_name, sc_gender, sc_tier, sc_dob, sc_record_status) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)", staging_data)
        print("✅ Populated all DI tables")

        conn.commit()

        print("\\n" + "=" * 60)
        print("✅ COMPLETE CLOUD TPC SETUP FINISHED!")
        print("=" * 60)

        # Final verification
        cursor.execute("SHOW TABLES")
        tables = [row[0] for row in cursor.fetchall()]

        print(f"\\nFinal status:")
        print(f"Total tables: {len(tables)}")

        total_records = 0
        populated_tables = 0

        for table in sorted(tables):
            cursor.execute(f"SELECT COUNT(*) FROM {table}")
            count = cursor.fetchone()[0]
            if count > 0:
                populated_tables += 1
                total_records += count
                print(f"  ✅ {table:<25} {count:>6} records")
            else:
                print(f"  ⚠️ {table:<25} {count:>6} records")

        print(f"\\nSummary: {populated_tables}/{len(tables)} tables have data, {total_records} total records")

        return True

    except Exception as e:
        print(f"❌ Error: {e}")
        conn.rollback()
        return False
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    complete_cloud_setup()