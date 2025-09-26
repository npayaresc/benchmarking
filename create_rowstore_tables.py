#!/usr/bin/env python3
"""
Create ROWSTORE versions of OLTP tables for optimal performance
Based on correct SingleStore syntax
"""

import mysql.connector
import os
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

def create_rowstore_tpc_c_tables(cursor):
    """Create TPC-C tables as ROWSTORE"""
    print("Creating TPC-C ROWSTORE tables...")

    # Drop existing tables first
    tpc_c_tables = ['tpc_c_warehouses', 'tpc_c_districts', 'tpc_c_customers', 'tpc_c_items', 'tpc_c_stock',
                    'tpc_c_orders', 'tpc_c_order_lines', 'tpc_c_new_orders', 'tpc_c_history']

    for table in tpc_c_tables:
        cursor.execute(f"DROP TABLE IF EXISTS {table}")

    # TPC-C Warehouses (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_c_warehouses (
            w_id INT NOT NULL PRIMARY KEY,
            w_name VARCHAR(10),
            w_street_1 VARCHAR(20),
            w_street_2 VARCHAR(20),
            w_city VARCHAR(20),
            w_state CHAR(2),
            w_zip CHAR(9),
            w_tax DECIMAL(4,4),
            w_ytd DECIMAL(12,2),
            SHARD KEY `w_id` (w_id)
        )
    """)

    # TPC-C Districts (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_c_districts (
            d_id INT NOT NULL,
            d_w_id INT NOT NULL,
            d_name VARCHAR(10),
            d_street_1 VARCHAR(20),
            d_street_2 VARCHAR(20),
            d_city VARCHAR(20),
            d_state CHAR(2),
            d_zip CHAR(9),
            d_tax DECIMAL(4,4),
            d_ytd DECIMAL(12,2),
            d_next_o_id INT,
            PRIMARY KEY (d_w_id, d_id),
            SHARD KEY `d_w_id` (d_w_id)
        )
    """)

    # TPC-C Customers (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_c_customers (
            c_id INT NOT NULL,
            c_d_id INT NOT NULL,
            c_w_id INT NOT NULL,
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
            PRIMARY KEY (c_w_id, c_d_id, c_id),
            SHARD KEY `c_w_id` (c_w_id, c_d_id),
            KEY idx_customer_last (c_last)
        )
    """)

    # TPC-C Items (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_c_items (
            i_id INT NOT NULL PRIMARY KEY,
            i_im_id INT,
            i_name VARCHAR(24),
            i_price DECIMAL(5,2),
            i_data VARCHAR(50),
            SHARD KEY `i_id` (i_id)
        )
    """)

    # TPC-C Stock (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_c_stock (
            s_i_id INT NOT NULL,
            s_w_id INT NOT NULL,
            s_quantity INT,
            s_dist_01 CHAR(24),
            s_dist_02 CHAR(24),
            s_dist_03 CHAR(24),
            s_dist_04 CHAR(24),
            s_dist_05 CHAR(24),
            s_dist_06 CHAR(24),
            s_dist_07 CHAR(24),
            s_dist_08 CHAR(24),
            s_dist_09 CHAR(24),
            s_dist_10 CHAR(24),
            s_ytd DECIMAL(8,0),
            s_order_cnt INT,
            s_remote_cnt INT,
            s_data VARCHAR(50),
            PRIMARY KEY (s_w_id, s_i_id),
            SHARD KEY `s_w_id` (s_w_id, s_i_id)
        )
    """)

    # TPC-C Orders (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_c_orders (
            o_id INT NOT NULL,
            o_d_id INT NOT NULL,
            o_w_id INT NOT NULL,
            o_c_id INT,
            o_entry_d TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            o_carrier_id INT,
            o_ol_cnt INT,
            o_all_local INT,
            PRIMARY KEY (o_w_id, o_d_id, o_id),
            SHARD KEY `o_w_id` (o_w_id, o_d_id)
        )
    """)

    # TPC-C Order Lines (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_c_order_lines (
            ol_o_id INT NOT NULL,
            ol_d_id INT NOT NULL,
            ol_w_id INT NOT NULL,
            ol_number INT NOT NULL,
            ol_i_id INT,
            ol_supply_w_id INT,
            ol_delivery_d TIMESTAMP NULL,
            ol_quantity INT,
            ol_amount DECIMAL(6,2),
            ol_dist_info CHAR(24),
            PRIMARY KEY (ol_w_id, ol_d_id, ol_o_id, ol_number),
            SHARD KEY `ol_w_id` (ol_w_id, ol_d_id)
        )
    """)

    # TPC-C New Orders (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_c_new_orders (
            no_o_id INT NOT NULL,
            no_d_id INT NOT NULL,
            no_w_id INT NOT NULL,
            PRIMARY KEY (no_w_id, no_d_id, no_o_id),
            SHARD KEY `no_w_id` (no_w_id, no_d_id)
        )
    """)

    # TPC-C History (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_c_history (
            h_c_id INT,
            h_c_d_id INT,
            h_c_w_id INT,
            h_d_id INT,
            h_w_id INT,
            h_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            h_amount DECIMAL(6,2),
            h_data VARCHAR(24),
            SHARD KEY `h_w_id` (h_w_id, h_d_id)
        )
    """)

def create_rowstore_tpc_iot_tables(cursor):
    """Create TPC-IoT device management tables as ROWSTORE"""
    print("Creating TPC-IoT ROWSTORE tables...")

    # Drop existing tables first
    tpc_iot_tables = ['tpc_iot_device_types', 'tpc_iot_locations', 'tpc_iot_devices', 'tpc_iot_device_events']

    for table in tpc_iot_tables:
        cursor.execute(f"DROP TABLE IF EXISTS {table}")

    # TPC-IoT Device Types (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_iot_device_types (
            dev_type_id INT NOT NULL PRIMARY KEY,
            type_name VARCHAR(50),
            type_description TEXT,
            manufacturer VARCHAR(100),
            model VARCHAR(50),
            SHARD KEY `dev_type_id` (dev_type_id)
        )
    """)

    # TPC-IoT Locations (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_iot_locations (
            location_id INT NOT NULL PRIMARY KEY,
            location_name VARCHAR(100),
            latitude DECIMAL(10,8),
            longitude DECIMAL(11,8),
            altitude DECIMAL(8,2),
            city VARCHAR(50),
            country VARCHAR(50),
            SHARD KEY `location_id` (location_id)
        )
    """)

    # TPC-IoT Devices (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_iot_devices (
            dev_id INT NOT NULL PRIMARY KEY,
            dev_type_id INT,
            location_id INT,
            dev_name VARCHAR(100),
            installation_date DATE,
            status VARCHAR(20),
            firmware_version VARCHAR(20),
            SHARD KEY `dev_id` (dev_id),
            KEY idx_type (dev_type_id),
            KEY idx_location (location_id)
        )
    """)

    # TPC-IoT Device Events (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_iot_device_events (
            event_id BIGINT NOT NULL AUTO_INCREMENT,
            device_id INT NOT NULL,
            event_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            event_type VARCHAR(50),
            event_severity VARCHAR(10),
            event_message TEXT,
            resolved_timestamp TIMESTAMP NULL,
            PRIMARY KEY (device_id, event_timestamp, event_id),
            SHARD KEY `device_id` (device_id),
            KEY idx_timestamp (event_timestamp),
            KEY idx_severity (event_severity)
        )
    """)

def create_rowstore_tpc_e_tables(cursor):
    """Create TPC-E trading tables as ROWSTORE"""
    print("Creating TPC-E ROWSTORE tables...")

    # Drop existing tables first
    tpc_e_tables = ['tpc_e_broker', 'tpc_e_customer', 'tpc_e_customer_account', 'tpc_e_security',
                    'tpc_e_trade', 'tpc_e_last_trade', 'tpc_e_market_watch']

    for table in tpc_e_tables:
        cursor.execute(f"DROP TABLE IF EXISTS {table}")

    # TPC-E Broker (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_e_broker (
            b_id BIGINT NOT NULL PRIMARY KEY,
            b_name VARCHAR(100) NOT NULL,
            b_num_trades INT,
            b_status CHAR(4),
            SHARD KEY `b_id` (b_id)
        )
    """)

    # TPC-E Customer (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_e_customer (
            c_id BIGINT NOT NULL PRIMARY KEY,
            c_tax_id VARCHAR(20),
            c_st_id VARCHAR(4),
            c_l_name VARCHAR(30),
            c_f_name VARCHAR(30),
            c_m_name CHAR(1),
            c_gndr CHAR(1),
            c_tier TINYINT,
            c_dob DATE,
            c_ad_id BIGINT,
            c_ctry_1 VARCHAR(3),
            c_area_1 VARCHAR(3),
            c_local_1 VARCHAR(10),
            c_ext_1 VARCHAR(5),
            c_ctry_2 VARCHAR(3),
            c_area_2 VARCHAR(3),
            c_local_2 VARCHAR(10),
            c_ext_2 VARCHAR(5),
            c_ctry_3 VARCHAR(3),
            c_area_3 VARCHAR(3),
            c_local_3 VARCHAR(10),
            c_ext_3 VARCHAR(5),
            c_email_1 VARCHAR(50),
            c_email_2 VARCHAR(50),
            SHARD KEY `c_id` (c_id)
        )
    """)

    # TPC-E Customer Account (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_e_customer_account (
            ca_id BIGINT NOT NULL PRIMARY KEY,
            ca_b_id BIGINT NOT NULL,
            ca_c_id BIGINT NOT NULL,
            ca_name VARCHAR(50),
            ca_tax_st TINYINT,
            ca_bal DECIMAL(12,2),
            SHARD KEY `ca_id` (ca_id),
            KEY idx_broker (ca_b_id)
        )
    """)

    # TPC-E Security (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_e_security (
            s_symb CHAR(15) NOT NULL PRIMARY KEY,
            s_issue VARCHAR(70),
            s_st_id VARCHAR(4),
            s_name VARCHAR(70),
            s_ex_id VARCHAR(6),
            s_co_id BIGINT,
            s_num_out BIGINT,
            s_start_date DATE,
            s_exch_date DATE,
            s_pe DECIMAL(10,2),
            s_52wk_high DECIMAL(8,2),
            s_52wk_high_date DATE,
            s_52wk_low DECIMAL(8,2),
            s_52wk_low_date DATE,
            s_dividend DECIMAL(10,2),
            s_yield DECIMAL(5,2),
            SHARD KEY `s_symb` (s_symb)
        )
    """)

    # TPC-E Trade (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_e_trade (
            t_id BIGINT NOT NULL PRIMARY KEY,
            t_dts TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            t_st_id VARCHAR(4) NOT NULL,
            t_tt_id VARCHAR(3) NOT NULL,
            t_is_cash BOOLEAN,
            t_s_symb CHAR(15) NOT NULL,
            t_qty INT,
            t_bid_price DECIMAL(8,2),
            t_ca_id BIGINT NOT NULL,
            t_exec_name VARCHAR(64),
            t_trade_price DECIMAL(8,2),
            t_chrg DECIMAL(10,2),
            t_comm DECIMAL(10,2),
            t_tax DECIMAL(10,2),
            t_lifo BOOLEAN,
            SHARD KEY `t_id` (t_id),
            KEY idx_symbol (t_s_symb),
            KEY idx_account (t_ca_id),
            KEY idx_timestamp (t_dts)
        )
    """)

    # TPC-E Last Trade (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_e_last_trade (
            lt_s_symb CHAR(15) NOT NULL PRIMARY KEY,
            lt_dts TIMESTAMP,
            lt_price DECIMAL(8,2),
            lt_open_price DECIMAL(8,2),
            lt_vol INT,
            SHARD KEY `lt_s_symb` (lt_s_symb)
        )
    """)

    # TPC-E Market Watch (ROWSTORE)
    cursor.execute("""
        CREATE ROWSTORE TABLE tpc_e_market_watch (
            mw_wl_id BIGINT,
            mw_s_symb CHAR(15),
            mw_date_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            mw_price DECIMAL(8,2),
            mw_volume INT,
            SHARD KEY `mw_wl_id` (mw_wl_id, mw_s_symb),
            KEY idx_symbol_time (mw_s_symb, mw_date_time)
        )
    """)

def main():
    print('🔄 Creating ROWSTORE Tables for OLTP Benchmarks')
    print('=' * 55)

    conn = get_connection()
    cursor = conn.cursor()

    try:
        # Create ROWSTORE tables for OLTP workloads
        create_rowstore_tpc_c_tables(cursor)
        conn.commit()
        print("  ✅ TPC-C ROWSTORE tables created")

        create_rowstore_tpc_e_tables(cursor)
        conn.commit()
        print("  ✅ TPC-E ROWSTORE tables created")

        create_rowstore_tpc_iot_tables(cursor)
        conn.commit()
        print("  ✅ TPC-IoT ROWSTORE tables created")

        # Verify storage types
        print(f'\n🔍 Verification - Storage Types:')
        cursor.execute('''
            SELECT table_name, storage_type
            FROM information_schema.tables
            WHERE table_schema = 'benchmark_db'
            AND table_name LIKE 'tpc_%'
            ORDER BY table_name
        ''')

        rowstore_count = 0
        columnstore_count = 0

        for table_name, storage_type in cursor.fetchall():
            status = "✓" if storage_type == "ROWSTORE" else "○"
            print(f'  {status} {table_name:<32} | {storage_type}')
            if storage_type == "ROWSTORE":
                rowstore_count += 1
            else:
                columnstore_count += 1

        print(f'\n📈 Final Storage Distribution:')
        print(f'  ROWSTORE tables: {rowstore_count} (OLTP optimized)')
        print(f'  COLUMNSTORE tables: {columnstore_count} (Analytical optimized)')

        print(f'\n✅ ROWSTORE tables created successfully!')
        print(f'    - TPC-C: All tables are ROWSTORE for optimal OLTP performance')
        print(f'    - TPC-E: All tables are ROWSTORE for optimal trading performance')
        print(f'    - TPC-IoT: Device tables are ROWSTORE for optimal device management')
        print(f'    - TPC-H: Remains COLUMNSTORE for analytical queries')
        print(f'    - TPC-DI: Remains COLUMNSTORE for data integration')

    except Exception as e:
        print(f'❌ Error: {e}')
        conn.rollback()
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    main()