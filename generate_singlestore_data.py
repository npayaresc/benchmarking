#!/usr/bin/env python3
"""
SingleStore Data Generation Script
Generates test data compatible with the created SingleStore schema
"""

import singlestoredb as s2
import random
import string
from datetime import datetime, timedelta
import argparse
from faker import Faker

fake = Faker()

def generate_singlestore_data():
    """Generate test data for SingleStore TPC benchmark"""

    print("=" * 60)
    print("SingleStore Data Generation")
    print("=" * 60)

    conn = s2.connect(
        host='localhost',
        port=3306,
        database='benchmark_db',
        user='root',
        password='root'
    )
    cursor = conn.cursor()

    try:
        # 1. Generate basic reference data
        print("\n1. Generating regions and nations...")

        # Regions
        regions_data = [
            (1, 'NORTH AMERICA', 'lar deposits. blithely final packages cajole'),
            (2, 'SOUTH AMERICA', 'hily express accounts. even, final deposits haggle'),
            (3, 'EUROPE', 'ly final courts cajole furiously final excuse'),
            (4, 'MIDDLE EAST', 'uickly special accounts cajole carefully blithely'),
            (5, 'ASIA', 'ges. thinly even packs cajole')
        ]

        cursor.executemany("""
            INSERT INTO regions (r_regionkey, r_name, r_comment)
            VALUES (%s, %s, %s)
            ON DUPLICATE KEY UPDATE r_name = VALUES(r_name)
        """, regions_data)

        # Nations
        nations_data = [
            (1, 'UNITED STATES', 1, 'y final packages. slow foxes cajole quickly'),
            (2, 'CANADA', 1, 'eas hang ironic, silent packages'),
            (3, 'BRAZIL', 2, 'y alongside of the pending deposits'),
            (4, 'ARGENTINA', 2, 'l foxes. pending, express pinto beans'),
            (5, 'UNITED KINGDOM', 3, 'ously. final, express gifts cajole'),
            (6, 'FRANCE', 3, 'refully. regular, ironic epitaphs'),
            (7, 'GERMANY', 3, 'l platelets. regular accounts'),
            (8, 'SAUDI ARABIA', 4, 'ts. silent requests haggle'),
            (9, 'IRAN', 4, 'efully alongside the slyly final'),
            (10, 'CHINA', 5, 'es. fluffily pending packages'),
            (11, 'JAPAN', 5, 'ously. final, express gifts'),
            (12, 'INDIA', 5, 'ess excuses cajole slyly')
        ]

        cursor.executemany("""
            INSERT INTO nations (n_nationkey, n_name, n_regionkey, n_comment)
            VALUES (%s, %s, %s, %s)
            ON DUPLICATE KEY UPDATE n_name = VALUES(n_name)
        """, nations_data)

        print(f"✓ Created {len(regions_data)} regions and {len(nations_data)} nations")

        # 2. Generate suppliers
        print("\n2. Generating suppliers...")
        suppliers_data = []
        for i in range(50):
            suppliers_data.append((
                fake.company()[:25],
                fake.address()[:40],
                random.randint(1, 12),  # nation key
                fake.phone_number()[:15],
                random.uniform(-999.99, 9999.99),
                fake.sentence(nb_words=10)[:101]
            ))

        cursor.executemany("""
            INSERT INTO suppliers (s_name, s_address, s_nationkey, s_phone, s_acctbal, s_comment)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, suppliers_data)
        print(f"✓ Created {len(suppliers_data)} suppliers")

        # 3. Generate warehouses
        print("\n3. Generating warehouses...")
        warehouses_data = []
        for i in range(10):
            warehouses_data.append((
                f"WH{i+1:02d}",  # Shortened to fit w_name VARCHAR(10)
                fake.street_address()[:20],
                fake.secondary_address()[:20] if random.random() < 0.5 else None,
                fake.city()[:20],
                fake.state_abbr()[:2],
                fake.zipcode()[:9],
                random.uniform(0.0, 0.2),
                random.uniform(300000.00, 500000.00)
            ))

        cursor.executemany("""
            INSERT INTO warehouses (w_name, w_street_1, w_street_2, w_city, w_state, w_zip, w_tax, w_ytd)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
        """, warehouses_data)
        print(f"✓ Created {len(warehouses_data)} warehouses")

        # Get warehouse IDs for districts
        cursor.execute("SELECT id FROM warehouses")
        warehouse_ids = [row[0] for row in cursor.fetchall()]

        # 4. Generate districts
        print("\n4. Generating districts...")
        districts_data = []
        for warehouse_id in warehouse_ids:
            for i in range(10):  # 10 districts per warehouse
                districts_data.append((
                    warehouse_id,
                    f"D{i+1:02d}",  # Shortened to fit d_name VARCHAR(10)
                    fake.street_address()[:20],
                    fake.secondary_address()[:20] if random.random() < 0.5 else None,
                    fake.city()[:20],
                    fake.state_abbr()[:2],
                    fake.zipcode()[:9],
                    random.uniform(0.0, 0.2),
                    random.uniform(30000.00, 50000.00),
                    3001  # next order id
                ))

        cursor.executemany("""
            INSERT INTO districts (warehouse_id, d_name, d_street_1, d_street_2, d_city, d_state, d_zip, d_tax, d_ytd, d_next_o_id)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """, districts_data)
        print(f"✓ Created {len(districts_data)} districts")

        # 5. Generate users
        print("\n5. Generating users...")
        users_data = []
        for i in range(1000):
            users_data.append((
                fake.user_name()[:50],
                fake.email()[:100]
            ))

        cursor.executemany("""
            INSERT INTO users (username, email)
            VALUES (%s, %s)
        """, users_data)
        print(f"✓ Created {len(users_data)} users")

        # Get user IDs for orders
        cursor.execute("SELECT id FROM users LIMIT 100")
        user_ids = [row[0] for row in cursor.fetchall()]

        # 6. Generate products
        print("\n6. Generating products...")
        products_data = []
        categories = ['Electronics', 'Clothing', 'Books', 'Home', 'Sports', 'Toys']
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
        print(f"✓ Created {len(products_data)} products")

        # Get product IDs
        cursor.execute("SELECT id FROM products LIMIT 100")
        product_ids = [row[0] for row in cursor.fetchall()]

        # 7. Generate orders
        print("\n7. Generating orders...")
        orders_data = []
        statuses = ['pending', 'processing', 'shipped', 'delivered', 'cancelled']
        for i in range(5000):
            orders_data.append((
                random.choice(user_ids),
                fake.date_time_this_year(),
                random.choice(statuses),
                random.uniform(10.00, 500.00)
            ))

        cursor.executemany("""
            INSERT INTO orders (user_id, order_date, status, total_amount)
            VALUES (%s, %s, %s, %s)
        """, orders_data)
        print(f"✓ Created {len(orders_data)} orders")

        # 8. Generate IoT device types
        print("\n8. Generating IoT device types...")
        device_types_data = [
            ('Temperature Sensor', 'TempCorp', 'TC-2000', 'sensor', 0.5, 60, 100, 99.5),
            ('Humidity Sensor', 'HumidTech', 'HT-150', 'sensor', 0.3, 60, 50, 98.0),
            ('Pressure Sensor', 'PressTech', 'PT-300', 'sensor', 0.8, 30, 200, 99.0),
            ('Light Sensor', 'LuxCorp', 'LC-400', 'sensor', 0.2, 120, 10, 95.0),
            ('Motion Detector', 'MotionTech', 'MT-500', 'sensor', 1.0, 1, 20, 99.9),
            ('Smart Thermostat', 'ThermoSmart', 'TS-600', 'actuator', 5.0, 10, 0, 99.0),
            ('Smart Switch', 'SwitchTech', 'ST-700', 'actuator', 2.0, 5, 0, 98.5),
            ('IoT Gateway', 'GatewayCorp', 'GC-800', 'gateway', 15.0, 0, 1000, 99.5),
            ('Edge Controller', 'EdgeTech', 'ET-900', 'controller', 25.0, 0, 500, 99.8),
            ('Environmental Monitor', 'EnviroTech', 'EM-1000', 'sensor', 3.0, 15, 300, 98.8)
        ]

        cursor.executemany("""
            INSERT INTO device_types (dt_name, dt_manufacturer, dt_model, dt_category,
                                    dt_power_consumption, dt_data_rate, dt_range_meters, dt_accuracy_percent)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
        """, device_types_data)
        print(f"✓ Created {len(device_types_data)} device types")

        # 9. Generate locations
        print("\n9. Generating IoT locations...")
        locations_data = []
        for i in range(50):
            locations_data.append((
                None if i < 10 else random.randint(1, 10),  # parent_id for hierarchy
                f"Location {i+1}",
                random.choice(['building', 'floor', 'room', 'zone']),
                fake.address()[:200],
                fake.city()[:50],
                fake.state()[:50],
                fake.country()[:50],
                fake.latitude(),
                fake.longitude(),
                random.uniform(10.0, 10000.0),
                random.randint(1, 500)
            ))

        cursor.executemany("""
            INSERT INTO locations (loc_parent_id, loc_name, loc_type, loc_address,
                                 loc_city, loc_state, loc_country, loc_latitude, loc_longitude,
                                 loc_area_sqm, loc_capacity)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """, locations_data)
        print(f"✓ Created {len(locations_data)} locations")

        # 10. Generate devices
        print("\n10. Generating IoT devices...")
        cursor.execute("SELECT dt_id FROM device_types")
        device_type_ids = [row[0] for row in cursor.fetchall()]

        cursor.execute("SELECT loc_id FROM locations")
        location_ids = [row[0] for row in cursor.fetchall()]

        devices_data = []
        for i in range(100):
            devices_data.append((
                f"DEV{random.randint(100000, 999999)}",
                random.choice(device_type_ids),
                random.choice(location_ids),
                f"Device {i+1}",
                random.choices(['active', 'inactive', 'maintenance', 'error'],
                              weights=[85, 5, 5, 5])[0],
                f"v{random.randint(1,5)}.{random.randint(0,9)}.{random.randint(0,9)}",
                fake.date_time_this_month(),
                random.uniform(10, 100) if random.random() < 0.7 else None,
                f"NET_{random.randint(1000, 9999)}"
            ))

        cursor.executemany("""
            INSERT INTO devices (dev_serial, dev_type_id, dev_location_id, dev_name, dev_status,
                               dev_firmware_version, dev_last_seen, dev_battery_level, dev_network_id)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
        """, devices_data)
        print(f"✓ Created {len(devices_data)} devices")

        # 11. Generate sensor data (COLUMNSTORE table)
        print("\n11. Generating sensor data...")
        cursor.execute("SELECT dev_id FROM devices")
        device_ids = [row[0] for row in cursor.fetchall()]

        sensor_data = []
        metric_types = ['temperature', 'humidity', 'pressure', 'light', 'motion']
        units = {'temperature': 'C', 'humidity': '%', 'pressure': 'Pa', 'light': 'lux', 'motion': 'bool'}

        # Generate data for the last 7 days
        end_time = datetime.now()
        start_time = end_time - timedelta(days=7)

        for _ in range(10000):  # Generate 10k sensor readings
            device_id = random.choice(device_ids)
            metric_type = random.choice(metric_types)

            # Generate realistic values based on metric type
            if metric_type == 'temperature':
                value = random.uniform(18.0, 30.0)
            elif metric_type == 'humidity':
                value = random.uniform(30.0, 80.0)
            elif metric_type == 'pressure':
                value = random.uniform(980.0, 1020.0)
            elif metric_type == 'light':
                value = random.uniform(0.0, 1000.0)
            else:  # motion
                value = random.choice([0, 1])

            timestamp = fake.date_time_between(start_date=start_time, end_date=end_time)
            quality = random.choices(['good', 'poor', 'bad'], weights=[90, 8, 2])[0]

            sensor_data.append((
                device_id, timestamp, metric_type, value, units[metric_type], quality
            ))

        # Insert in batches
        batch_size = 1000
        for i in range(0, len(sensor_data), batch_size):
            batch = sensor_data[i:i + batch_size]
            cursor.executemany("""
                INSERT INTO sensor_data (sd_device_id, sd_timestamp, sd_metric_type,
                                       sd_value, sd_unit, sd_quality)
                VALUES (%s, %s, %s, %s, %s, %s)
            """, batch)
            print(f"  Inserted {min(i + batch_size, len(sensor_data))}/{len(sensor_data)} sensor readings")

        # 12. Generate benchmark logs
        print("\n12. Generating benchmark logs...")
        benchmark_data = []
        test_names = ['OLTP_INSERT', 'OLTP_UPDATE', 'OLAP_SELECT', 'IoT_INSERT', 'DI_BATCH']
        operations = ['INSERT', 'UPDATE', 'SELECT', 'DELETE', 'JOIN']

        for _ in range(1000):
            benchmark_data.append((
                random.choice(test_names),
                random.choice(operations),
                random.uniform(0.1, 1000.0),  # duration_ms
                fake.date_time_this_month(),
                random.randint(1, 10),  # thread_id
                random.choices([True, False], weights=[95, 5])[0],  # success
                fake.sentence() if random.random() < 0.05 else None  # error_message
            ))

        cursor.executemany("""
            INSERT INTO benchmark_logs (test_name, operation, duration_ms, timestamp, thread_id, success, error_message)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
        """, benchmark_data)
        print(f"✓ Created {len(benchmark_data)} benchmark log entries")

        # 13. Generate DI batch control data
        print("\n13. Generating DI batch control data...")
        batch_data = []
        for i in range(10):
            batch_data.append((
                1000 + i,  # batch_number
                fake.date_between(start_date='-30d', end_date='today'),
                random.choices(['COMPLETED', 'RUNNING', 'FAILED'], weights=[80, 15, 5])[0],
                random.randint(500, 2000),  # records_processed
                random.randint(0, 50),  # records_rejected
                random.choice(['EXTRACT', 'TRANSFORM', 'LOAD', 'VALIDATE'])
            ))

        cursor.executemany("""
            INSERT INTO batch_control (bc_batch_number, bc_batch_date, bc_status,
                                     bc_records_processed, bc_records_rejected, bc_phase)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, batch_data)
        print(f"✓ Created {len(batch_data)} batch control records")

        # Commit all changes
        conn.commit()

        # Final verification
        print("\n" + "=" * 60)
        print("DATA GENERATION COMPLETED!")
        print("=" * 60)

        cursor.execute("""
            SELECT
                TABLE_NAME,
                TABLE_ROWS,
                ENGINE
            FROM information_schema.TABLES
            WHERE TABLE_SCHEMA = 'benchmark_db'
            AND TABLE_ROWS > 0
            ORDER BY TABLE_ROWS DESC
        """)

        print("\\nTables with data:")
        for table_name, rows, engine in cursor.fetchall():
            print(f"  {table_name:<25} {rows:>8} rows ({engine})")

    except Exception as e:
        print(f"❌ Error: {e}")
        conn.rollback()
        return False
    finally:
        cursor.close()
        conn.close()

    return True

if __name__ == "__main__":
    generate_singlestore_data()