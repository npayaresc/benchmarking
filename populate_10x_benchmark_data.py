#!/usr/bin/env python3
"""
Populate All Benchmark-Specific Tables with 10X Test Data
Creates realistic scale test data for each TPC benchmark type
"""

import mysql.connector
import os
import random
import datetime
from dotenv import load_dotenv

def get_connection():
    load_dotenv()
    return mysql.connector.connect(
        host=os.getenv('LOCAL_SINGLESTORE_HOST', 'localhost'),
        port=int(os.getenv('LOCAL_SINGLESTORE_PORT', 3306)),
        user=os.getenv('LOCAL_SINGLESTORE_USER', 'root'),
        password=os.getenv('LOCAL_SINGLESTORE_PASSWORD', 'root'),
        database=os.getenv('LOCAL_SINGLESTORE_DATABASE', 'benchmark_db')
    )

def populate_tpc_c_data_10x(cursor, conn):
    """Populate TPC-C tables with 10X test data"""
    print("Populating TPC-C data (10X scale)...")

    # Populate Warehouses (100 warehouses - 10x)
    print("  - Warehouses (100)...")
    cursor.execute("TRUNCATE tpc_c_warehouses")
    warehouses = []
    for w_id in range(1, 101):
        warehouses.append((
            w_id, f'WH{w_id}', f'St{w_id}', f'St2{w_id}',
            f'City{w_id}', 'CA', '12345', 0.1000, 300000.00
        ))

    cursor.executemany("""
        INSERT INTO tpc_c_warehouses
        (w_id, w_name, w_street_1, w_street_2, w_city, w_state, w_zip, w_tax, w_ytd)
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """, warehouses)

    # Populate Districts (1000 districts - 10 per warehouse)
    print("  - Districts (1000)...")
    cursor.execute("TRUNCATE tpc_c_districts")
    districts = []
    for w_id in range(1, 101):
        for d_id in range(1, 11):
            districts.append((
                d_id, w_id, f'D{d_id}', f'DSt{d_id}', f'DSt2{d_id}',
                f'DCty{d_id}', 'CA', '12345', 0.1000, 30000.00, 3001
            ))

    cursor.executemany("""
        INSERT INTO tpc_c_districts
        (d_id, d_w_id, d_name, d_street_1, d_street_2, d_city, d_state, d_zip, d_tax, d_ytd, d_next_o_id)
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """, districts)

    # Populate Items (10,000 items - 10x)
    print("  - Items (10,000)...")
    cursor.execute("TRUNCATE tpc_c_items")
    items = []
    for i_id in range(1, 10001):
        items.append((
            i_id, random.randint(1, 10000), f'Item{i_id}',
            round(random.uniform(1.00, 100.00), 2), f'Data{i_id}'
        ))

        if len(items) >= 1000:
            cursor.executemany("""
                INSERT INTO tpc_c_items
                (i_id, i_im_id, i_name, i_price, i_data)
                VALUES (%s,%s,%s,%s,%s)
            """, items)
            conn.commit()
            print(f"    Inserted {len(items)} items...")
            items = []

    if items:
        cursor.executemany("""
            INSERT INTO tpc_c_items
            (i_id, i_im_id, i_name, i_price, i_data)
            VALUES (%s,%s,%s,%s,%s)
        """, items)

    # Populate Stock (1,000,000 stock records - 10,000 items x 100 warehouses)
    print("  - Stock (1,000,000 records)...")
    cursor.execute("TRUNCATE tpc_c_stock")
    stock_data = []
    batch_count = 0

    for w_id in range(1, 101):
        for i_id in range(1, 10001):
            stock_data.append((
                i_id, w_id, random.randint(10, 100),
                f'DIST01-{i_id:06d}', f'DIST02-{i_id:06d}', f'DIST03-{i_id:06d}',
                f'DIST04-{i_id:06d}', f'DIST05-{i_id:06d}', f'DIST06-{i_id:06d}',
                f'DIST07-{i_id:06d}', f'DIST08-{i_id:06d}', f'DIST09-{i_id:06d}',
                f'DIST10-{i_id:06d}', 0, 0, 0, f'Stock data {i_id}'
            ))

            if len(stock_data) >= 5000:
                cursor.executemany("""
                    INSERT INTO tpc_c_stock
                    (s_i_id, s_w_id, s_quantity, s_dist_01, s_dist_02, s_dist_03, s_dist_04, s_dist_05,
                     s_dist_06, s_dist_07, s_dist_08, s_dist_09, s_dist_10, s_ytd, s_order_cnt, s_remote_cnt, s_data)
                    VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
                """, stock_data)
                conn.commit()
                batch_count += 1
                print(f"    Inserted batch {batch_count} (5,000 stock records)...")
                stock_data = []

    if stock_data:
        cursor.executemany("""
            INSERT INTO tpc_c_stock
            (s_i_id, s_w_id, s_quantity, s_dist_01, s_dist_02, s_dist_03, s_dist_04, s_dist_05,
             s_dist_06, s_dist_07, s_dist_08, s_dist_09, s_dist_10, s_ytd, s_order_cnt, s_remote_cnt, s_data)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, stock_data)

    # Populate Customers (3,000,000 customers - 300 per district x 1000 districts)
    print("  - Customers (3,000,000)...")
    cursor.execute("TRUNCATE tpc_c_customers")
    customers = []
    batch_count = 0

    for w_id in range(1, 101):
        for d_id in range(1, 11):
            for c_id in range(1, 3001):  # 3000 customers per district (10x)
                customers.append((
                    c_id, d_id, w_id, f'First{c_id}', 'O', f'Last{c_id}',
                    f'Street{c_id}', f'Street2{c_id}', f'City{c_id}', 'CA', '12345',
                    f'555-{c_id:04d}', 'GC', 50000.00, 0.1000, -500.00, 10.00, 1, 0,
                    f'Customer data for {c_id}'
                ))

                if len(customers) >= 5000:
                    cursor.executemany("""
                        INSERT INTO tpc_c_customers
                        (c_id, c_d_id, c_w_id, c_first, c_middle, c_last, c_street_1, c_street_2,
                         c_city, c_state, c_zip, c_phone, c_credit, c_credit_lim, c_discount,
                         c_balance, c_ytd_payment, c_payment_cnt, c_delivery_cnt, c_data)
                        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
                    """, customers)
                    conn.commit()
                    batch_count += 1
                    print(f"    Inserted batch {batch_count} (5,000 customers)...")
                    customers = []

    if customers:
        cursor.executemany("""
            INSERT INTO tpc_c_customers
            (c_id, c_d_id, c_w_id, c_first, c_middle, c_last, c_street_1, c_street_2,
             c_city, c_state, c_zip, c_phone, c_credit, c_credit_lim, c_discount,
             c_balance, c_ytd_payment, c_payment_cnt, c_delivery_cnt, c_data)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, customers)

    print("  ✅ TPC-C data populated (10X scale)")

def populate_tpc_h_data_10x(cursor, conn):
    """Populate TPC-H tables with 10X test data"""
    print("Populating TPC-H data (10X scale)...")

    # Populate Region (same 5 regions)
    print("  - Regions (5)...")
    cursor.execute("TRUNCATE tpc_h_region")
    regions = [
        (0, 'AFRICA', 'Eastern Africa'),
        (1, 'AMERICA', 'North America'),
        (2, 'ASIA', 'Southeast Asia'),
        (3, 'EUROPE', 'Western Europe'),
        (4, 'MIDDLE EAST', 'Middle East')
    ]
    cursor.executemany("""
        INSERT INTO tpc_h_region (r_regionkey, r_name, r_comment)
        VALUES (%s,%s,%s)
    """, regions)

    # Populate Nation (250 nations - 10x)
    print("  - Nations (250)...")
    cursor.execute("TRUNCATE tpc_h_nation")
    nations = []
    base_nation_names = ['ALGERIA', 'ARGENTINA', 'BRAZIL', 'CANADA', 'EGYPT', 'ETHIOPIA', 'FRANCE', 'GERMANY',
                        'INDIA', 'INDONESIA', 'IRAN', 'IRAQ', 'JAPAN', 'JORDAN', 'KENYA', 'MOROCCO',
                        'MOZAMBIQUE', 'PERU', 'CHINA', 'ROMANIA', 'SAUDI ARABIA', 'VIETNAM', 'RUSSIA',
                        'UNITED KINGDOM', 'UNITED STATES']

    for i in range(250):
        base_name = base_nation_names[i % len(base_nation_names)]
        suffix = i // len(base_nation_names) + 1
        nation_name = f'{base_name}_{suffix}' if suffix > 1 else base_name
        nations.append((i, nation_name, i % 5, f'Nation comment for {nation_name}'))

    cursor.executemany("""
        INSERT INTO tpc_h_nation (n_nationkey, n_name, n_regionkey, n_comment)
        VALUES (%s,%s,%s,%s)
    """, nations)

    # Populate Supplier (1,000 suppliers - 10x)
    print("  - Suppliers (1,000)...")
    cursor.execute("TRUNCATE tpc_h_supplier")
    suppliers = []
    for s_id in range(1, 1001):
        suppliers.append((
            s_id, f'Supplier#{s_id:09d}', f'Address {s_id}', s_id % 250,
            f'{s_id % 100:02d}-{s_id % 1000:03d}-{s_id % 10000:04d}', round(random.uniform(-999.99, 9999.99), 2),
            f'Supplier comment {s_id}'
        ))

    cursor.executemany("""
        INSERT INTO tpc_h_supplier
        (s_suppkey, s_name, s_address, s_nationkey, s_phone, s_acctbal, s_comment)
        VALUES (%s,%s,%s,%s,%s,%s,%s)
    """, suppliers)

    # Populate Customer (10,000 customers - 10x)
    print("  - Customers (10,000)...")
    cursor.execute("TRUNCATE tpc_h_customer")
    customers = []
    segments = ['AUTOMOBILE', 'BUILDING', 'FURNITURE', 'MACHINERY', 'HOUSEHOLD']

    for c_id in range(1, 10001):
        customers.append((
            c_id, f'Customer#{c_id:09d}', f'Address {c_id}', c_id % 250,
            f'{c_id % 100:02d}-{c_id % 1000:03d}-{c_id % 10000:04d}', round(random.uniform(-999.99, 9999.99), 2),
            segments[c_id % 5], f'Customer comment {c_id}'
        ))

        if len(customers) >= 1000:
            cursor.executemany("""
                INSERT INTO tpc_h_customer
                (c_custkey, c_name, c_address, c_nationkey, c_phone, c_acctbal, c_mktsegment, c_comment)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
            """, customers)
            conn.commit()
            customers = []

    if customers:
        cursor.executemany("""
            INSERT INTO tpc_h_customer
            (c_custkey, c_name, c_address, c_nationkey, c_phone, c_acctbal, c_mktsegment, c_comment)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
        """, customers)

    print("  ✅ TPC-H data populated (10X scale)")

def populate_tpc_e_data_10x(cursor, conn):
    """Populate TPC-E tables with 10X test data"""
    print("Populating TPC-E data (10X scale)...")

    # Populate Broker (200 brokers - 10x)
    print("  - Brokers (200)...")
    cursor.execute("TRUNCATE tpc_e_broker")
    brokers = []
    for b_id in range(1, 201):
        brokers.append((
            b_id, f'Broker {b_id}', random.randint(0, 10000), 'ACTV'
        ))

    cursor.executemany("""
        INSERT INTO tpc_e_broker (b_id, b_name, b_num_trades, b_status)
        VALUES (%s,%s,%s,%s)
    """, brokers)

    # Populate Customer (10,000 customers - 10x)
    print("  - Customers (10,000)...")
    cursor.execute("TRUNCATE tpc_e_customer")
    customers = []
    for c_id in range(1, 10001):
        customers.append((
            c_id, f'TAX{c_id:010d}', 'ACTV', f'LastName{c_id}', f'FirstName{c_id}',
            'M', random.choice(['M', 'F']), random.randint(1, 3),
            datetime.date(1950 + c_id % 50, 1 + c_id % 12, 1 + c_id % 28),
            c_id, '001', '555', f'{c_id:07d}', '1234',
            None, None, None, None, None, None, None, None,
            f'user{c_id}@example.com', None
        ))

        if len(customers) >= 1000:
            cursor.executemany("""
                INSERT INTO tpc_e_customer
                (c_id, c_tax_id, c_st_id, c_l_name, c_f_name, c_m_name, c_gndr, c_tier, c_dob, c_ad_id,
                 c_ctry_1, c_area_1, c_local_1, c_ext_1, c_ctry_2, c_area_2, c_local_2, c_ext_2,
                 c_ctry_3, c_area_3, c_local_3, c_ext_3, c_email_1, c_email_2)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
            """, customers)
            conn.commit()
            customers = []

    if customers:
        cursor.executemany("""
            INSERT INTO tpc_e_customer
            (c_id, c_tax_id, c_st_id, c_l_name, c_f_name, c_m_name, c_gndr, c_tier, c_dob, c_ad_id,
             c_ctry_1, c_area_1, c_local_1, c_ext_1, c_ctry_2, c_area_2, c_local_2, c_ext_2,
             c_ctry_3, c_area_3, c_local_3, c_ext_3, c_email_1, c_email_2)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, customers)

    # Populate Customer Account (20,000 accounts - 10x)
    print("  - Customer Accounts (20,000)...")
    cursor.execute("TRUNCATE tpc_e_customer_account")
    accounts = []
    for ca_id in range(1, 20001):
        accounts.append((
            ca_id, (ca_id % 200) + 1, (ca_id % 10000) + 1, f'Account {ca_id}',
            random.randint(0, 1), round(random.uniform(1000.00, 100000.00), 2)
        ))

        if len(accounts) >= 1000:
            cursor.executemany("""
                INSERT INTO tpc_e_customer_account (ca_id, ca_b_id, ca_c_id, ca_name, ca_tax_st, ca_bal)
                VALUES (%s,%s,%s,%s,%s,%s)
            """, accounts)
            conn.commit()
            accounts = []

    if accounts:
        cursor.executemany("""
            INSERT INTO tpc_e_customer_account (ca_id, ca_b_id, ca_c_id, ca_name, ca_tax_st, ca_bal)
            VALUES (%s,%s,%s,%s,%s,%s)
        """, accounts)

    # Populate Security (1,000 securities - 10x)
    print("  - Securities (1,000)...")
    cursor.execute("TRUNCATE tpc_e_security")
    securities = []
    for i in range(1, 1001):
        symbol = f'SYM{i:04d}'
        securities.append((
            symbol, f'Issue {symbol}', 'ACTV', f'Company {symbol}', 'NYSE',
            i, random.randint(1000000, 10000000),
            datetime.date(2020, 1, 1), datetime.date(2020, 1, 1),
            round(random.uniform(10.0, 50.0), 2), round(random.uniform(20.0, 100.0), 2),
            datetime.date(2023, 1, 1), round(random.uniform(10.0, 80.0), 2),
            datetime.date(2023, 1, 1), round(random.uniform(0.5, 5.0), 2),
            round(random.uniform(1.0, 10.0), 2)
        ))

        if len(securities) >= 1000:
            cursor.executemany("""
                INSERT INTO tpc_e_security
                (s_symb, s_issue, s_st_id, s_name, s_ex_id, s_co_id, s_num_out, s_start_date, s_exch_date,
                 s_pe, s_52wk_high, s_52wk_high_date, s_52wk_low, s_52wk_low_date, s_dividend, s_yield)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
            """, securities)
            conn.commit()
            securities = []

    # Populate Last Trade (1,000 last trades - 10x)
    print("  - Last Trades (1,000)...")
    cursor.execute("TRUNCATE tpc_e_last_trade")
    last_trades = []
    for i in range(1, 1001):
        symbol = f'SYM{i:04d}'
        last_trades.append((
            symbol, datetime.datetime.now(), round(random.uniform(20.0, 100.0), 2),
            round(random.uniform(20.0, 100.0), 2), random.randint(100, 10000)
        ))

    cursor.executemany("""
        INSERT INTO tpc_e_last_trade (lt_s_symb, lt_dts, lt_price, lt_open_price, lt_vol)
        VALUES (%s,%s,%s,%s,%s)
    """, last_trades)

    print("  ✅ TPC-E data populated (10X scale)")

def populate_tpc_iot_data_10x(cursor, conn):
    """Populate TPC-IoT tables with 10X test data"""
    print("Populating TPC-IoT data (10X scale)...")

    # Populate Device Types (50 device types - 10x)
    print("  - Device Types (50)...")
    cursor.execute("TRUNCATE tpc_iot_device_types")
    device_types = []
    base_types = [
        ('Temperature Sensor', 'Measures ambient temperature', 'SensorCorp', 'TEMP'),
        ('Humidity Sensor', 'Measures relative humidity', 'SensorCorp', 'HUM'),
        ('Pressure Sensor', 'Measures atmospheric pressure', 'TechSensors', 'PRESS'),
        ('Motion Detector', 'Detects movement', 'SecureTech', 'MOTION'),
        ('Light Sensor', 'Measures light intensity', 'PhotoSense', 'LIGHT')
    ]

    for i in range(50):
        base_type = base_types[i % len(base_types)]
        device_types.append((
            i + 1, f'{base_type[0]} {i//5 + 1}', base_type[1], base_type[2], f'{base_type[3]}-{i+100}'
        ))

    cursor.executemany("""
        INSERT INTO tpc_iot_device_types
        (dev_type_id, type_name, type_description, manufacturer, model)
        VALUES (%s,%s,%s,%s,%s)
    """, device_types)

    # Populate Locations (100 locations - 10x)
    print("  - Locations (100)...")
    cursor.execute("TRUNCATE tpc_iot_locations")
    locations = []
    base_cities = ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix', 'Philadelphia', 'San Antonio', 'San Diego', 'Dallas', 'San Jose']

    for i in range(100):
        base_city = base_cities[i % len(base_cities)]
        locations.append((
            i + 1, f'{base_city} Datacenter {i//10 + 1}', 40.7128 + i * 0.01, -74.0060 + i * 0.01,
            100.0 + i * 1, base_city, 'USA'
        ))

    cursor.executemany("""
        INSERT INTO tpc_iot_locations
        (location_id, location_name, latitude, longitude, altitude, city, country)
        VALUES (%s,%s,%s,%s,%s,%s,%s)
    """, locations)

    # Populate Devices (1,000 devices - 10x)
    print("  - Devices (1,000)...")
    cursor.execute("TRUNCATE tpc_iot_devices")
    devices = []
    for dev_id in range(1, 1001):
        devices.append((
            dev_id, (dev_id % 50) + 1, (dev_id % 100) + 1, f'Device_{dev_id}',
            datetime.date(2023, 1, 1), 'active', 'v1.0.0'
        ))

    cursor.executemany("""
        INSERT INTO tpc_iot_devices
        (dev_id, dev_type_id, location_id, dev_name, installation_date, status, firmware_version)
        VALUES (%s,%s,%s,%s,%s,%s,%s)
    """, devices)

    print("  ✅ TPC-IoT data populated (10X scale)")

def populate_tpc_di_data_10x(cursor, conn):
    """Populate TPC-DI tables with 10X test data"""
    print("Populating TPC-DI data (10X scale)...")

    # Populate Batch Control (100 batches - 10x)
    print("  - Batch Control (100)...")
    cursor.execute("TRUNCATE tpc_di_batch_control")
    batches = []
    for batch_id in range(1, 101):
        batches.append((
            batch_id, datetime.date.today() - datetime.timedelta(days=100-batch_id),
            'COMPLETED', 'LOAD', datetime.datetime.now() - datetime.timedelta(hours=batch_id),
            datetime.datetime.now() - datetime.timedelta(hours=batch_id-1),
            batch_id * 1000, batch_id * 10
        ))

    cursor.executemany("""
        INSERT INTO tpc_di_batch_control
        (bc_batch_number, bc_batch_date, bc_status, bc_phase, bc_start_time, bc_end_time, bc_records_processed, bc_records_failed)
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
    """, batches)

    # Populate Transform Rules (30 rules - 10x)
    print("  - Transform Rules (30)...")
    cursor.execute("TRUNCATE tpc_di_transform_rules")
    base_rules = [
        ('Customer Validation', 'VALIDATION', 'staging_customer', 'customer', 'CHECK phone IS NOT NULL', 'ACTIVE'),
        ('Address Standardization', 'TRANSFORMATION', 'staging_customer', 'customer', 'UPPER(address)', 'ACTIVE'),
        ('Revenue Aggregation', 'AGGREGATION', 'order_line', 'revenue_summary', 'SUM(revenue) GROUP BY date', 'ACTIVE')
    ]

    rules = []
    for i in range(30):
        base_rule = base_rules[i % len(base_rules)]
        rules.append((
            f'{base_rule[0]} {i//3 + 1}', base_rule[1], base_rule[2], base_rule[3], base_rule[4], base_rule[5]
        ))

    cursor.executemany("""
        INSERT INTO tpc_di_transform_rules
        (rule_name, rule_type, source_table, target_table, rule_logic, rule_status)
        VALUES (%s,%s,%s,%s,%s,%s)
    """, rules)

    print("  ✅ TPC-DI data populated (10X scale)")

def main():
    print("🚀 Populating All Benchmark-Specific Data (10X SCALE)")
    print("=" * 60)

    conn = get_connection()
    cursor = conn.cursor()

    try:
        # Populate all benchmark data at 10X scale
        populate_tpc_c_data_10x(cursor, conn)
        conn.commit()

        populate_tpc_h_data_10x(cursor, conn)
        conn.commit()

        populate_tpc_e_data_10x(cursor, conn)
        conn.commit()

        populate_tpc_iot_data_10x(cursor, conn)
        conn.commit()

        populate_tpc_di_data_10x(cursor, conn)
        conn.commit()

        # Verify data counts
        print("\n📊 Data Population Summary (10X Scale):")
        benchmark_tables = [
            'tpc_c_warehouses', 'tpc_c_districts', 'tpc_c_customers', 'tpc_c_items', 'tpc_c_stock',
            'tpc_h_region', 'tpc_h_nation', 'tpc_h_supplier', 'tpc_h_customer',
            'tpc_e_broker', 'tpc_e_customer', 'tpc_e_customer_account', 'tpc_e_security', 'tpc_e_last_trade',
            'tpc_iot_device_types', 'tpc_iot_locations', 'tpc_iot_devices',
            'tpc_di_batch_control', 'tpc_di_transform_rules'
        ]

        total_rows = 0
        for table in benchmark_tables:
            try:
                cursor.execute(f"SELECT COUNT(*) FROM {table}")
                count = cursor.fetchone()[0]
                total_rows += count
                print(f"  {table:<30}: {count:>10,} rows")
            except Exception as e:
                print(f"  {table:<30}: Error - {e}")

        print(f"\n🎯 Total Data Scale:")
        print(f"  Total Rows: {total_rows:,}")
        print(f"  Scale Factor: 10X")
        print(f"  TPC-C Customers: 3,000,000")
        print(f"  TPC-C Stock Records: 1,000,000")
        print(f"  TPC-H Customers: 10,000")
        print(f"  TPC-E Accounts: 20,000")

        print(f"\n✅ Successfully populated all benchmark data at 10X scale!")

    except Exception as e:
        print(f"❌ Error: {e}")
        conn.rollback()
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    main()