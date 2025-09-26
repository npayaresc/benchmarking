#!/usr/bin/env python3
"""
Complete TPC Data Generation for SingleStore Cloud
Generates all data needed for TPC-C, TPC-H, TPC-IoT, and TPC-DI benchmarks
"""

from cloud_connector import SingleStoreConnector
from faker import Faker
import random
from datetime import datetime, timedelta

fake = Faker()

def generate_complete_cloud_data():
    """Generate complete TPC benchmark data for cloud"""

    print("=" * 60)
    print("COMPLETE TPC DATA GENERATION FOR CLOUD")
    print("=" * 60)

    connector = SingleStoreConnector('cloud')
    conn = connector.get_connection()
    cursor = conn.cursor()

    try:
        # 1. Regions and Nations (already exists, skip if populated)
        cursor.execute("SELECT COUNT(*) FROM regions")
        if cursor.fetchone()[0] == 0:
            print("1. Generating regions and nations...")
            regions_data = [
                (1, 'NORTH AMERICA', 'lar deposits. blithely final packages cajole'),
                (2, 'SOUTH AMERICA', 'hily express accounts. even, final deposits haggle'),
                (3, 'EUROPE', 'ly final courts cajole furiously final excuse'),
                (4, 'MIDDLE EAST', 'uickly special accounts cajole carefully blithely'),
                (5, 'ASIA', 'ges. thinly even packs cajole')
            ]
            cursor.executemany("INSERT INTO regions (r_regionkey, r_name, r_comment) VALUES (%s, %s, %s) ON DUPLICATE KEY UPDATE r_name = VALUES(r_name)", regions_data)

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
            cursor.executemany("INSERT INTO nations (n_nationkey, n_name, n_regionkey, n_comment) VALUES (%s, %s, %s, %s) ON DUPLICATE KEY UPDATE n_name = VALUES(n_name)", nations_data)
            print("✓ Created regions and nations")

        # 2. Warehouses
        cursor.execute("SELECT COUNT(*) FROM warehouses")
        if cursor.fetchone()[0] == 0:
            print("2. Generating warehouses...")
            warehouses_data = []
            for i in range(5):  # Reduced number to avoid range issues
                warehouses_data.append((
                    f"WH{i+1:02d}",
                    fake.street_address()[:20],
                    fake.secondary_address()[:20] if random.random() < 0.5 else None,
                    fake.city()[:20],
                    fake.state_abbr()[:2],
                    fake.zipcode()[:9],
                    random.uniform(0.0, 0.2),
                    random.uniform(300000.00, 500000.00)
                ))
            cursor.executemany("INSERT INTO warehouses (w_name, w_street_1, w_street_2, w_city, w_state, w_zip, w_tax, w_ytd) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)", warehouses_data)
            print(f"✓ Created {len(warehouses_data)} warehouses")

        # Get warehouse IDs
        cursor.execute("SELECT id FROM warehouses")
        warehouse_ids = [row[0] for row in cursor.fetchall()]

        # 3. Districts
        cursor.execute("SELECT COUNT(*) FROM districts")
        if cursor.fetchone()[0] == 0:
            print("3. Generating districts...")
            districts_data = []
            for warehouse_id in warehouse_ids[:5]:  # Limit to avoid range issues
                for i in range(5):  # 5 districts per warehouse instead of 10
                    districts_data.append((
                        warehouse_id,
                        f"D{i+1:02d}",
                        fake.street_address()[:20],
                        fake.secondary_address()[:20] if random.random() < 0.5 else None,
                        fake.city()[:20],
                        fake.state_abbr()[:2],
                        fake.zipcode()[:9],
                        random.uniform(0.0, 0.2),
                        random.uniform(30000.00, 50000.00),
                        3001
                    ))
            cursor.executemany("INSERT INTO districts (warehouse_id, d_name, d_street_1, d_street_2, d_city, d_state, d_zip, d_tax, d_ytd, d_next_o_id) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)", districts_data)
            print(f"✓ Created {len(districts_data)} districts")

        # Get district data
        cursor.execute("SELECT warehouse_id, id FROM districts")
        districts = cursor.fetchall()

        # 4. TPC-C Customers
        cursor.execute("SELECT COUNT(*) FROM customers")
        if cursor.fetchone()[0] == 0:
            print("4. Generating TPC-C customers...")
            customers_data = []
            for i in range(500):  # Reduced for cloud
                if districts:
                    district = random.choice(districts)
                    customers_data.append((
                        district[0],  # c_w_id (warehouse_id)
                        district[1],  # c_d_id (district_id)
                        fake.first_name()[:16],
                        fake.first_name()[0:2],
                        fake.last_name()[:16],
                        fake.street_address()[:20],
                        fake.secondary_address()[:20] if random.random() < 0.5 else None,
                        fake.city()[:20],
                        fake.state_abbr()[:2],
                        fake.zipcode()[:9],
                        fake.phone_number()[:16],
                        random.choice(['GC', 'BC']),
                        random.uniform(1000.00, 50000.00),
                        random.uniform(0.0, 0.5),
                        random.uniform(-1000.00, 10000.00),
                        random.uniform(0.00, 50000.00),
                        random.randint(0, 100),
                        random.randint(0, 100),
                        fake.text(max_nb_chars=500)
                    ))

            cursor.executemany("""
                INSERT INTO customers (c_w_id, c_d_id, c_first, c_middle, c_last, c_street_1, c_street_2,
                                     c_city, c_state, c_zip, c_phone, c_credit, c_credit_lim, c_discount,
                                     c_balance, c_ytd_payment, c_payment_cnt, c_delivery_cnt, c_data)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, customers_data)
            print(f"✓ Created {len(customers_data)} TPC-C customers")

        # 5. Stock
        cursor.execute("SELECT COUNT(*) FROM stock")
        if cursor.fetchone()[0] == 0:
            print("5. Generating stock...")
            # Get product IDs for stock
            cursor.execute("SELECT id FROM products LIMIT 100")
            product_ids = [row[0] for row in cursor.fetchall()]

            stock_data = []
            for warehouse_id in warehouse_ids:
                for product_id in product_ids[:50]:  # Limit items per warehouse
                    stock_data.append((
                        warehouse_id,
                        product_id,
                        random.randint(1, 100),
                        fake.lexify(text='?' * 24),
                        fake.lexify(text='?' * 24),
                        fake.lexify(text='?' * 24),
                        fake.lexify(text='?' * 24),
                        fake.lexify(text='?' * 24),
                        random.randint(0, 10000),
                        random.randint(0, 100),
                        random.randint(0, 10),
                        fake.lexify(text='?' * 50)
                    ))

            cursor.executemany("""
                INSERT INTO stock (s_w_id, s_i_id, s_quantity, s_dist_01, s_dist_02, s_dist_03, s_dist_04, s_dist_05,
                                 s_ytd, s_order_cnt, s_remote_cnt, s_data)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, stock_data)
            print(f"✓ Created {len(stock_data)} stock items")

        # 6. IoT Device Types
        cursor.execute("SELECT COUNT(*) FROM device_types")
        if cursor.fetchone()[0] == 0:
            print("6. Generating IoT device types...")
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

        # 7. Locations
        cursor.execute("SELECT COUNT(*) FROM locations")
        if cursor.fetchone()[0] == 0:
            print("7. Generating locations...")
            locations_data = []
            for i in range(30):  # Reduced for cloud
                locations_data.append((
                    None if i < 5 else random.randint(1, 5),
                    f"Location {i+1}",
                    random.choice(['building', 'floor', 'room', 'zone']),
                    fake.address()[:200],
                    fake.city()[:50],
                    fake.state()[:50],
                    fake.country()[:50],
                    fake.latitude(),
                    fake.longitude(),
                    random.uniform(10.0, 1000.0),
                    random.randint(1, 100)
                ))
            cursor.executemany("""
                INSERT INTO locations (loc_parent_id, loc_name, loc_type, loc_address,
                                     loc_city, loc_state, loc_country, loc_latitude, loc_longitude,
                                     loc_area_sqm, loc_capacity)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, locations_data)
            print(f"✓ Created {len(locations_data)} locations")

        # 8. Devices
        cursor.execute("SELECT COUNT(*) FROM devices")
        if cursor.fetchone()[0] == 0:
            print("8. Generating devices...")
            cursor.execute("SELECT dt_id FROM device_types")
            device_type_ids = [row[0] for row in cursor.fetchall()]
            cursor.execute("SELECT loc_id FROM locations")
            location_ids = [row[0] for row in cursor.fetchall()]

            devices_data = []
            for i in range(50):  # Reduced for cloud
                devices_data.append((
                    f"DEV{random.randint(100000, 999999)}",
                    random.choice(device_type_ids),
                    random.choice(location_ids),
                    f"Device {i+1}",
                    random.choices(['active', 'inactive', 'maintenance'], weights=[85, 10, 5])[0],
                    f"v{random.randint(1,3)}.{random.randint(0,9)}",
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

        # 9. Sensor Data
        cursor.execute("SELECT COUNT(*) FROM sensor_data")
        if cursor.fetchone()[0] == 0:
            print("9. Generating sensor data...")
            cursor.execute("SELECT dev_id FROM devices")
            device_ids = [row[0] for row in cursor.fetchall()]

            sensor_data = []
            metric_types = ['temperature', 'humidity', 'pressure', 'light']
            units = {'temperature': 'C', 'humidity': '%', 'pressure': 'Pa', 'light': 'lux'}

            end_time = datetime.now()
            start_time = end_time - timedelta(days=3)

            for _ in range(2000):  # Reduced for cloud
                device_id = random.choice(device_ids)
                metric_type = random.choice(metric_types)

                if metric_type == 'temperature':
                    value = random.uniform(18.0, 30.0)
                elif metric_type == 'humidity':
                    value = random.uniform(30.0, 80.0)
                elif metric_type == 'pressure':
                    value = random.uniform(980.0, 1020.0)
                else:  # light
                    value = random.uniform(0.0, 1000.0)

                timestamp = fake.date_time_between(start_date=start_time, end_date=end_time)
                quality = random.choices(['good', 'poor'], weights=[95, 5])[0]

                sensor_data.append((device_id, timestamp, metric_type, value, units[metric_type], quality))

            # Insert in batches
            batch_size = 500
            for i in range(0, len(sensor_data), batch_size):
                batch = sensor_data[i:i + batch_size]
                cursor.executemany("""
                    INSERT INTO sensor_data (sd_device_id, sd_timestamp, sd_metric_type,
                                           sd_value, sd_unit, sd_quality)
                    VALUES (%s, %s, %s, %s, %s, %s)
                """, batch)
                print(f"  Inserted {min(i + batch_size, len(sensor_data))}/{len(sensor_data)} sensor readings")
            print("✓ Created sensor data")

        # 10. Order Items (fix missing order items)
        cursor.execute("SELECT COUNT(*) FROM order_items")
        if cursor.fetchone()[0] == 0:
            print("10. Generating order items...")
            cursor.execute("SELECT id, user_id FROM orders")
            orders = cursor.fetchall()
            cursor.execute("SELECT id FROM products LIMIT 100")
            product_ids = [row[0] for row in cursor.fetchall()]

            order_items_data = []
            for order_id, user_id in orders[:500]:  # Limit orders
                num_items = random.randint(1, 5)
                for _ in range(num_items):
                    product_id = random.choice(product_ids)
                    quantity = random.randint(1, 10)
                    price = random.uniform(10.00, 500.00)
                    order_items_data.append((order_id, product_id, quantity, price))

            cursor.executemany("""
                INSERT INTO order_items (order_id, product_id, quantity, price)
                VALUES (%s, %s, %s, %s)
            """, order_items_data)
            print(f"✓ Created {len(order_items_data)} order items")

        # 11. Part Suppliers
        cursor.execute("SELECT COUNT(*) FROM part_suppliers")
        if cursor.fetchone()[0] == 0:
            print("11. Generating part suppliers...")
            cursor.execute("SELECT id FROM products LIMIT 50")
            part_keys = [row[0] for row in cursor.fetchall()]
            cursor.execute("SELECT s_suppkey FROM suppliers")
            supp_keys = [row[0] for row in cursor.fetchall()]

            ps_data = []
            for part_key in part_keys:
                for supp_key in random.sample(supp_keys, min(3, len(supp_keys))):
                    ps_data.append((
                        part_key,
                        supp_key,
                        random.randint(1, 1000),
                        random.uniform(1.00, 100.00),
                        fake.sentence()[:199]
                    ))

            cursor.executemany("""
                INSERT INTO part_suppliers (ps_partkey, ps_suppkey, ps_availqty, ps_supplycost, ps_comment)
                VALUES (%s, %s, %s, %s, %s)
            """, ps_data)
            print(f"✓ Created {len(ps_data)} part supplier relationships")

        # 12. History
        cursor.execute("SELECT COUNT(*) FROM history")
        if cursor.fetchone()[0] == 0:
            print("12. Generating history...")
            cursor.execute("SELECT id, c_w_id, c_d_id FROM customers LIMIT 100")
            customers_sample = cursor.fetchall()

            history_data = []
            for customer_id, w_id, d_id in customers_sample:
                for _ in range(random.randint(1, 5)):
                    history_data.append((
                        customer_id, d_id, w_id, d_id, w_id,
                        fake.date_time_this_year(),
                        random.uniform(10.00, 500.00),
                        fake.lexify(text='?' * 24)
                    ))

            cursor.executemany("""
                INSERT INTO history (h_c_id, h_c_d_id, h_c_w_id, h_d_id, h_w_id, h_date, h_amount, h_data)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
            """, history_data)
            print(f"✓ Created {len(history_data)} history records")

        # 13. Batch Control and Staging Customer (DI)
        cursor.execute("SELECT COUNT(*) FROM batch_control")
        if cursor.fetchone()[0] == 0:
            print("13. Generating DI data...")
            batch_data = []
            for i in range(5):
                batch_data.append((
                    2000 + i,
                    fake.date_between(start_date='-30d', end_date='today'),
                    random.choice(['COMPLETED', 'RUNNING']),
                    random.randint(500, 2000),
                    random.randint(0, 50),
                    'COMPLETED'
                ))
            cursor.executemany("""
                INSERT INTO batch_control (bc_batch_number, bc_batch_date, bc_status,
                                         bc_records_processed, bc_records_rejected, bc_phase)
                VALUES (%s, %s, %s, %s, %s, %s)
            """, batch_data)

            # Get batch IDs
            cursor.execute("SELECT bc_id FROM batch_control ORDER BY bc_id DESC LIMIT 5")
            batch_ids = [row[0] for row in cursor.fetchall()]

            # Staging customers
            customer_data = []
            for batch_id in batch_ids:
                for i in range(100):  # 100 customers per batch
                    customer_data.append((
                        batch_id,
                        f"CUST{random.randint(100000, 999999)}",
                        fake.first_name()[:50],
                        fake.last_name()[:50],
                        random.choice(['M', 'F']),
                        random.randint(1, 5),
                        fake.date_of_birth(minimum_age=18, maximum_age=80),
                        'PROCESSED'
                    ))

            cursor.executemany("""
                INSERT INTO staging_customer (sc_batch_id, sc_customer_id, sc_first_name, sc_last_name,
                                            sc_gender, sc_tier, sc_dob, sc_record_status)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
            """, customer_data)
            print(f"✓ Created {len(customer_data)} DI staging records")

        conn.commit()
        print("\n" + "=" * 60)
        print("✅ COMPLETE TPC DATA GENERATION FINISHED!")
        print("=" * 60)

        # Final verification
        cursor.execute("SHOW TABLES")
        tables = [row[0] for row in cursor.fetchall()]

        print("\nFinal data summary:")
        total_records = 0
        for table in sorted(tables):
            cursor.execute(f"SELECT COUNT(*) FROM {table}")
            count = cursor.fetchone()[0]
            if count > 0:
                print(f"  {table:<20} {count:>8} records")
                total_records += count

        print(f"\nTotal records across all tables: {total_records}")
        return True

    except Exception as e:
        print(f"❌ Error: {e}")
        conn.rollback()
        return False
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    generate_complete_cloud_data()