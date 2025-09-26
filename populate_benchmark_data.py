#!/usr/bin/env python3
"""
Populate All Benchmark-Specific Tables with Test Data
Creates comprehensive test data for each TPC benchmark type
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

def populate_tpc_c_data(cursor, conn):
    """Populate TPC-C tables with test data"""
    print("Populating TPC-C data...")

    # Populate Warehouses (10 warehouses)
    print("  - Warehouses...")
    cursor.execute("TRUNCATE tpc_c_warehouses")
    warehouses = []
    for w_id in range(1, 11):
        warehouses.append((
            w_id, f'WH{w_id}', f'St{w_id}', f'St2{w_id}',
            f'City{w_id}', 'CA', '12345', 0.1000, 300000.00
        ))

    cursor.executemany("""
        INSERT INTO tpc_c_warehouses
        (w_id, w_name, w_street_1, w_street_2, w_city, w_state, w_zip, w_tax, w_ytd)
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """, warehouses)

    # Populate Districts (10 districts per warehouse)
    print("  - Districts...")
    cursor.execute("TRUNCATE tpc_c_districts")
    districts = []
    for w_id in range(1, 11):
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

    # Populate Items (1000 items)
    print("  - Items...")
    cursor.execute("TRUNCATE tpc_c_items")
    items = []
    for i_id in range(1, 1001):
        items.append((
            i_id, random.randint(1, 10000), f'Item{i_id}',
            round(random.uniform(1.00, 100.00), 2), f'Data{i_id}'
        ))

    cursor.executemany("""
        INSERT INTO tpc_c_items
        (i_id, i_im_id, i_name, i_price, i_data)
        VALUES (%s,%s,%s,%s,%s)
    """, items)

    # Populate Stock (items per warehouse)
    print("  - Stock...")
    cursor.execute("TRUNCATE tpc_c_stock")
    stock_data = []
    for w_id in range(1, 11):
        for i_id in range(1, 1001):
            stock_data.append((
                i_id, w_id, random.randint(10, 100),
                f'DIST01-{i_id:06d}', f'DIST02-{i_id:06d}', f'DIST03-{i_id:06d}',
                f'DIST04-{i_id:06d}', f'DIST05-{i_id:06d}', f'DIST06-{i_id:06d}',
                f'DIST07-{i_id:06d}', f'DIST08-{i_id:06d}', f'DIST09-{i_id:06d}',
                f'DIST10-{i_id:06d}', 0, 0, 0, f'Stock data {i_id}'
            ))

            if len(stock_data) >= 1000:
                cursor.executemany("""
                    INSERT INTO tpc_c_stock
                    (s_i_id, s_w_id, s_quantity, s_dist_01, s_dist_02, s_dist_03, s_dist_04, s_dist_05,
                     s_dist_06, s_dist_07, s_dist_08, s_dist_09, s_dist_10, s_ytd, s_order_cnt, s_remote_cnt, s_data)
                    VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
                """, stock_data)
                conn.commit()
                stock_data = []

    if stock_data:
        cursor.executemany("""
            INSERT INTO tpc_c_stock
            (s_i_id, s_w_id, s_quantity, s_dist_01, s_dist_02, s_dist_03, s_dist_04, s_dist_05,
             s_dist_06, s_dist_07, s_dist_08, s_dist_09, s_dist_10, s_ytd, s_order_cnt, s_remote_cnt, s_data)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, stock_data)

    # Populate Customers (300 customers per district)
    print("  - Customers...")
    cursor.execute("TRUNCATE tpc_c_customers")
    customers = []
    for w_id in range(1, 11):
        for d_id in range(1, 11):
            for c_id in range(1, 301):
                customers.append((
                    c_id, d_id, w_id, f'First{c_id}', 'O', f'Last{c_id}',
                    f'Street{c_id}', f'Street2{c_id}', f'City{c_id}', 'CA', '12345',
                    f'555-{c_id:04d}', 'GC', 50000.00, 0.1000, -500.00, 10.00, 1, 0,
                    f'Customer data for {c_id}'
                ))

                if len(customers) >= 1000:
                    cursor.executemany("""
                        INSERT INTO tpc_c_customers
                        (c_id, c_d_id, c_w_id, c_first, c_middle, c_last, c_street_1, c_street_2,
                         c_city, c_state, c_zip, c_phone, c_credit, c_credit_lim, c_discount,
                         c_balance, c_ytd_payment, c_payment_cnt, c_delivery_cnt, c_data)
                        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
                    """, customers)
                    conn.commit()
                    customers = []

    if customers:
        cursor.executemany("""
            INSERT INTO tpc_c_customers
            (c_id, c_d_id, c_w_id, c_first, c_middle, c_last, c_street_1, c_street_2,
             c_city, c_state, c_zip, c_phone, c_credit, c_credit_lim, c_discount,
             c_balance, c_ytd_payment, c_payment_cnt, c_delivery_cnt, c_data)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, customers)

    print("  ✅ TPC-C data populated")

def populate_tpc_h_data(cursor, conn):
    """Populate TPC-H tables with test data"""
    print("Populating TPC-H data...")

    # Populate Region
    print("  - Regions...")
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

    # Populate Nation
    print("  - Nations...")
    cursor.execute("TRUNCATE tpc_h_nation")
    nations = []
    nation_names = ['ALGERIA', 'ARGENTINA', 'BRAZIL', 'CANADA', 'EGYPT', 'ETHIOPIA', 'FRANCE', 'GERMANY',
                   'INDIA', 'INDONESIA', 'IRAN', 'IRAQ', 'JAPAN', 'JORDAN', 'KENYA', 'MOROCCO',
                   'MOZAMBIQUE', 'PERU', 'CHINA', 'ROMANIA', 'SAUDI ARABIA', 'VIETNAM', 'RUSSIA',
                   'UNITED KINGDOM', 'UNITED STATES']

    for i, name in enumerate(nation_names):
        nations.append((i, name, i % 5, f'Nation comment for {name}'))

    cursor.executemany("""
        INSERT INTO tpc_h_nation (n_nationkey, n_name, n_regionkey, n_comment)
        VALUES (%s,%s,%s,%s)
    """, nations)

    # Populate Supplier
    print("  - Suppliers...")
    cursor.execute("TRUNCATE tpc_h_supplier")
    suppliers = []
    for s_id in range(1, 101):
        suppliers.append((
            s_id, f'Supplier#{s_id:09d}', f'Address {s_id}', s_id % 25,
            f'{s_id % 100:02d}-{s_id % 1000:03d}-{s_id % 10000:04d}', round(random.uniform(-999.99, 9999.99), 2),
            f'Supplier comment {s_id}'
        ))

    cursor.executemany("""
        INSERT INTO tpc_h_supplier
        (s_suppkey, s_name, s_address, s_nationkey, s_phone, s_acctbal, s_comment)
        VALUES (%s,%s,%s,%s,%s,%s,%s)
    """, suppliers)

    # Populate Customer
    print("  - Customers...")
    cursor.execute("TRUNCATE tpc_h_customer")
    customers = []
    segments = ['AUTOMOBILE', 'BUILDING', 'FURNITURE', 'MACHINERY', 'HOUSEHOLD']

    for c_id in range(1, 1001):
        customers.append((
            c_id, f'Customer#{c_id:09d}', f'Address {c_id}', c_id % 25,
            f'{c_id % 100:02d}-{c_id % 1000:03d}-{c_id % 10000:04d}', round(random.uniform(-999.99, 9999.99), 2),
            segments[c_id % 5], f'Customer comment {c_id}'
        ))

    cursor.executemany("""
        INSERT INTO tpc_h_customer
        (c_custkey, c_name, c_address, c_nationkey, c_phone, c_acctbal, c_mktsegment, c_comment)
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
    """, customers)

    print("  ✅ TPC-H data populated")

def populate_tpc_e_data(cursor, conn):
    """Populate TPC-E tables with test data"""
    print("Populating TPC-E data...")

    # Populate Broker
    print("  - Brokers...")
    cursor.execute("TRUNCATE tpc_e_broker")
    brokers = []
    for b_id in range(1, 21):
        brokers.append((
            b_id, f'Broker {b_id}', random.randint(0, 1000), 'ACTV'
        ))

    cursor.executemany("""
        INSERT INTO tpc_e_broker (b_id, b_name, b_num_trades, b_status)
        VALUES (%s,%s,%s,%s)
    """, brokers)

    # Populate Customer
    print("  - Customers...")
    cursor.execute("TRUNCATE tpc_e_customer")
    customers = []
    for c_id in range(1, 1001):
        customers.append((
            c_id, f'TAX{c_id:010d}', 'ACTV', f'LastName{c_id}', f'FirstName{c_id}',
            'M', random.choice(['M', 'F']), random.randint(1, 3),
            datetime.date(1950 + c_id % 50, 1 + c_id % 12, 1 + c_id % 28),
            c_id, '001', '555', f'{c_id:07d}', '1234',
            None, None, None, None, None, None, None, None,
            f'user{c_id}@example.com', None
        ))

    cursor.executemany("""
        INSERT INTO tpc_e_customer
        (c_id, c_tax_id, c_st_id, c_l_name, c_f_name, c_m_name, c_gndr, c_tier, c_dob, c_ad_id,
         c_ctry_1, c_area_1, c_local_1, c_ext_1, c_ctry_2, c_area_2, c_local_2, c_ext_2,
         c_ctry_3, c_area_3, c_local_3, c_ext_3, c_email_1, c_email_2)
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """, customers)

    # Populate Customer Account
    print("  - Customer Accounts...")
    cursor.execute("TRUNCATE tpc_e_customer_account")
    accounts = []
    for ca_id in range(1, 2001):
        accounts.append((
            ca_id, (ca_id % 20) + 1, (ca_id % 1000) + 1, f'Account {ca_id}',
            random.randint(0, 1), round(random.uniform(1000.00, 100000.00), 2)
        ))

    cursor.executemany("""
        INSERT INTO tpc_e_customer_account (ca_id, ca_b_id, ca_c_id, ca_name, ca_tax_st, ca_bal)
        VALUES (%s,%s,%s,%s,%s,%s)
    """, accounts)

    # Populate Security
    print("  - Securities...")
    cursor.execute("TRUNCATE tpc_e_security")
    securities = []
    symbols = [f'SYM{i:03d}' for i in range(1, 101)]

    for i, symbol in enumerate(symbols):
        securities.append((
            symbol, f'Issue {symbol}', 'ACTV', f'Company {symbol}', 'NYSE',
            i + 1, random.randint(1000000, 10000000),
            datetime.date(2020, 1, 1), datetime.date(2020, 1, 1),
            round(random.uniform(10.0, 50.0), 2), round(random.uniform(20.0, 100.0), 2),
            datetime.date(2023, 1, 1), round(random.uniform(10.0, 80.0), 2),
            datetime.date(2023, 1, 1), round(random.uniform(0.5, 5.0), 2),
            round(random.uniform(1.0, 10.0), 2)
        ))

    cursor.executemany("""
        INSERT INTO tpc_e_security
        (s_symb, s_issue, s_st_id, s_name, s_ex_id, s_co_id, s_num_out, s_start_date, s_exch_date,
         s_pe, s_52wk_high, s_52wk_high_date, s_52wk_low, s_52wk_low_date, s_dividend, s_yield)
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """, securities)

    # Populate Last Trade
    print("  - Last Trades...")
    cursor.execute("TRUNCATE tpc_e_last_trade")
    last_trades = []
    for symbol in symbols:
        last_trades.append((
            symbol, datetime.datetime.now(), round(random.uniform(20.0, 100.0), 2),
            round(random.uniform(20.0, 100.0), 2), random.randint(100, 10000)
        ))

    cursor.executemany("""
        INSERT INTO tpc_e_last_trade (lt_s_symb, lt_dts, lt_price, lt_open_price, lt_vol)
        VALUES (%s,%s,%s,%s,%s)
    """, last_trades)

    print("  ✅ TPC-E data populated")

def populate_tpc_iot_data(cursor, conn):
    """Populate TPC-IoT tables with test data"""
    print("Populating TPC-IoT data...")

    # Populate Device Types
    print("  - Device Types...")
    cursor.execute("TRUNCATE tpc_iot_device_types")
    device_types = [
        (1, 'Temperature Sensor', 'Measures ambient temperature', 'SensorCorp', 'TEMP-100'),
        (2, 'Humidity Sensor', 'Measures relative humidity', 'SensorCorp', 'HUM-200'),
        (3, 'Pressure Sensor', 'Measures atmospheric pressure', 'TechSensors', 'PRESS-300'),
        (4, 'Motion Detector', 'Detects movement', 'SecureTech', 'MOTION-400'),
        (5, 'Light Sensor', 'Measures light intensity', 'PhotoSense', 'LIGHT-500')
    ]

    cursor.executemany("""
        INSERT INTO tpc_iot_device_types
        (dev_type_id, type_name, type_description, manufacturer, model)
        VALUES (%s,%s,%s,%s,%s)
    """, device_types)

    # Populate Locations
    print("  - Locations...")
    cursor.execute("TRUNCATE tpc_iot_locations")
    locations = []
    cities = ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix', 'Philadelphia', 'San Antonio', 'San Diego', 'Dallas', 'San Jose']

    for i, city in enumerate(cities, 1):
        locations.append((
            i, f'{city} Datacenter', 40.7128 + i * 0.1, -74.0060 + i * 0.1,
            100.0 + i * 10, city, 'USA'
        ))

    cursor.executemany("""
        INSERT INTO tpc_iot_locations
        (location_id, location_name, latitude, longitude, altitude, city, country)
        VALUES (%s,%s,%s,%s,%s,%s,%s)
    """, locations)

    # Populate Devices
    print("  - Devices...")
    cursor.execute("TRUNCATE tpc_iot_devices")
    devices = []
    for dev_id in range(1, 101):
        devices.append((
            dev_id, (dev_id % 5) + 1, (dev_id % 10) + 1, f'Device_{dev_id}',
            datetime.date(2023, 1, 1), 'active', 'v1.0.0'
        ))

    cursor.executemany("""
        INSERT INTO tpc_iot_devices
        (dev_id, dev_type_id, location_id, dev_name, installation_date, status, firmware_version)
        VALUES (%s,%s,%s,%s,%s,%s,%s)
    """, devices)

    print("  ✅ TPC-IoT data populated")

def populate_tpc_di_data(cursor, conn):
    """Populate TPC-DI tables with test data"""
    print("Populating TPC-DI data...")

    # Populate Batch Control
    print("  - Batch Control...")
    cursor.execute("TRUNCATE tpc_di_batch_control")
    batches = []
    for batch_id in range(1, 11):
        batches.append((
            batch_id, datetime.date.today() - datetime.timedelta(days=10-batch_id),
            'COMPLETED', 'LOAD', datetime.datetime.now() - datetime.timedelta(hours=batch_id),
            datetime.datetime.now() - datetime.timedelta(hours=batch_id-1),
            batch_id * 1000, batch_id * 10
        ))

    cursor.executemany("""
        INSERT INTO tpc_di_batch_control
        (bc_batch_number, bc_batch_date, bc_status, bc_phase, bc_start_time, bc_end_time, bc_records_processed, bc_records_failed)
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
    """, batches)

    # Populate Transform Rules
    print("  - Transform Rules...")
    cursor.execute("TRUNCATE tpc_di_transform_rules")
    rules = [
        ('Customer Validation', 'VALIDATION', 'staging_customer', 'customer', 'CHECK phone IS NOT NULL', 'ACTIVE'),
        ('Address Standardization', 'TRANSFORMATION', 'staging_customer', 'customer', 'UPPER(address)', 'ACTIVE'),
        ('Revenue Aggregation', 'AGGREGATION', 'order_line', 'revenue_summary', 'SUM(revenue) GROUP BY date', 'ACTIVE')
    ]

    cursor.executemany("""
        INSERT INTO tpc_di_transform_rules
        (rule_name, rule_type, source_table, target_table, rule_logic, rule_status)
        VALUES (%s,%s,%s,%s,%s,%s)
    """, rules)

    print("  ✅ TPC-DI data populated")

def main():
    print("🚀 Populating All Benchmark-Specific Data")
    print("=" * 50)

    conn = get_connection()
    cursor = conn.cursor()

    try:
        # Populate all benchmark data
        populate_tpc_c_data(cursor, conn)
        conn.commit()

        populate_tpc_h_data(cursor, conn)
        conn.commit()

        populate_tpc_e_data(cursor, conn)
        conn.commit()

        populate_tpc_iot_data(cursor, conn)
        conn.commit()

        populate_tpc_di_data(cursor, conn)
        conn.commit()

        # Verify data counts
        print("\n📊 Data Population Summary:")
        benchmark_tables = [
            'tpc_c_warehouses', 'tpc_c_districts', 'tpc_c_customers', 'tpc_c_items', 'tpc_c_stock',
            'tpc_h_region', 'tpc_h_nation', 'tpc_h_supplier', 'tpc_h_customer',
            'tpc_e_broker', 'tpc_e_customer', 'tpc_e_customer_account', 'tpc_e_security', 'tpc_e_last_trade',
            'tpc_iot_device_types', 'tpc_iot_locations', 'tpc_iot_devices',
            'tpc_di_batch_control', 'tpc_di_transform_rules'
        ]

        for table in benchmark_tables:
            try:
                cursor.execute(f"SELECT COUNT(*) FROM {table}")
                count = cursor.fetchone()[0]
                print(f"  {table:<30}: {count:>6} rows")
            except Exception as e:
                print(f"  {table:<30}: Error - {e}")

        print(f"\n✅ Successfully populated all benchmark data!")

    except Exception as e:
        print(f"❌ Error: {e}")
        conn.rollback()
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    main()