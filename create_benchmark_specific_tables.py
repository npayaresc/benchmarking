#!/usr/bin/env python3
"""
Create Benchmark-Specific Tables for All TPC Types
Each benchmark gets its own dedicated tables with prefixes to avoid conflicts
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

def create_tpc_c_tables(cursor):
    """Create TPC-C specific tables"""
    print("Creating TPC-C tables...")

    # TPC-C Warehouses
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_c_warehouses (
            w_id INT NOT NULL PRIMARY KEY,
            w_name VARCHAR(10),
            w_street_1 VARCHAR(20),
            w_street_2 VARCHAR(20),
            w_city VARCHAR(20),
            w_state CHAR(2),
            w_zip CHAR(9),
            w_tax DECIMAL(4,4),
            w_ytd DECIMAL(12,2),
            SHARD KEY (w_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-C Districts
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_c_districts (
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
            SHARD KEY (d_w_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-C Customers
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_c_customers (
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
            SHARD KEY (c_w_id, c_d_id),
            KEY idx_customer_last (c_last)
        ) ENGINE=ROWSTORE
    """)

    # TPC-C Items
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_c_items (
            i_id INT NOT NULL PRIMARY KEY,
            i_im_id INT,
            i_name VARCHAR(24),
            i_price DECIMAL(5,2),
            i_data VARCHAR(50),
            SHARD KEY (i_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-C Stock
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_c_stock (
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
            SHARD KEY (s_w_id, s_i_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-C Orders
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_c_orders (
            o_id INT NOT NULL,
            o_d_id INT NOT NULL,
            o_w_id INT NOT NULL,
            o_c_id INT,
            o_entry_d TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            o_carrier_id INT,
            o_ol_cnt INT,
            o_all_local INT,
            PRIMARY KEY (o_w_id, o_d_id, o_id),
            SHARD KEY (o_w_id, o_d_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-C Order Lines
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_c_order_lines (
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
            SHARD KEY (ol_w_id, ol_d_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-C New Orders
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_c_new_orders (
            no_o_id INT NOT NULL,
            no_d_id INT NOT NULL,
            no_w_id INT NOT NULL,
            PRIMARY KEY (no_w_id, no_d_id, no_o_id),
            SHARD KEY (no_w_id, no_d_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-C History
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_c_history (
            h_c_id INT,
            h_c_d_id INT,
            h_c_w_id INT,
            h_d_id INT,
            h_w_id INT,
            h_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            h_amount DECIMAL(6,2),
            h_data VARCHAR(24),
            SHARD KEY (h_w_id, h_d_id)
        ) ENGINE=ROWSTORE
    """)

def create_tpc_h_tables(cursor):
    """Create TPC-H specific tables"""
    print("Creating TPC-H tables...")

    # TPC-H Nation
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_h_nation (
            n_nationkey INT NOT NULL PRIMARY KEY,
            n_name CHAR(25) NOT NULL,
            n_regionkey INT NOT NULL,
            n_comment VARCHAR(152),
            SHARD KEY (n_nationkey)
        ) ENGINE=COLUMNSTORE
    """)

    # TPC-H Region
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_h_region (
            r_regionkey INT NOT NULL PRIMARY KEY,
            r_name CHAR(25) NOT NULL,
            r_comment VARCHAR(152),
            SHARD KEY (r_regionkey)
        ) ENGINE=COLUMNSTORE
    """)

    # TPC-H Part
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_h_part (
            p_partkey INT NOT NULL PRIMARY KEY,
            p_name VARCHAR(55) NOT NULL,
            p_mfgr CHAR(25) NOT NULL,
            p_brand CHAR(10) NOT NULL,
            p_type VARCHAR(25) NOT NULL,
            p_size INT NOT NULL,
            p_container CHAR(10) NOT NULL,
            p_retailprice DECIMAL(15,2) NOT NULL,
            p_comment VARCHAR(23) NOT NULL,
            SHARD KEY (p_partkey)
        ) ENGINE=COLUMNSTORE
    """)

    # TPC-H Supplier
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_h_supplier (
            s_suppkey INT NOT NULL PRIMARY KEY,
            s_name CHAR(25) NOT NULL,
            s_address VARCHAR(40) NOT NULL,
            s_nationkey INT NOT NULL,
            s_phone CHAR(15) NOT NULL,
            s_acctbal DECIMAL(15,2) NOT NULL,
            s_comment VARCHAR(101) NOT NULL,
            SHARD KEY (s_suppkey)
        ) ENGINE=COLUMNSTORE
    """)

    # TPC-H Part Supplier
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_h_partsupp (
            ps_partkey INT NOT NULL,
            ps_suppkey INT NOT NULL,
            ps_availqty INT NOT NULL,
            ps_supplycost DECIMAL(15,2) NOT NULL,
            ps_comment VARCHAR(199) NOT NULL,
            PRIMARY KEY (ps_partkey, ps_suppkey),
            SHARD KEY (ps_partkey, ps_suppkey)
        ) ENGINE=COLUMNSTORE
    """)

    # TPC-H Customer
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_h_customer (
            c_custkey INT NOT NULL PRIMARY KEY,
            c_name VARCHAR(25) NOT NULL,
            c_address VARCHAR(40) NOT NULL,
            c_nationkey INT NOT NULL,
            c_phone CHAR(15) NOT NULL,
            c_acctbal DECIMAL(15,2) NOT NULL,
            c_mktsegment CHAR(10) NOT NULL,
            c_comment VARCHAR(117) NOT NULL,
            SHARD KEY (c_custkey)
        ) ENGINE=COLUMNSTORE
    """)

    # TPC-H Orders
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_h_orders (
            o_orderkey BIGINT NOT NULL PRIMARY KEY,
            o_custkey INT NOT NULL,
            o_orderstatus CHAR(1) NOT NULL,
            o_totalprice DECIMAL(15,2) NOT NULL,
            o_orderdate DATE NOT NULL,
            o_orderpriority CHAR(15) NOT NULL,
            o_clerk CHAR(15) NOT NULL,
            o_shippriority INT NOT NULL,
            o_comment VARCHAR(79) NOT NULL,
            SHARD KEY (o_orderkey),
            KEY idx_orderdate (o_orderdate)
        ) ENGINE=COLUMNSTORE
    """)

    # TPC-H Lineitem
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_h_lineitem (
            l_orderkey BIGINT NOT NULL,
            l_partkey INT NOT NULL,
            l_suppkey INT NOT NULL,
            l_linenumber INT NOT NULL,
            l_quantity DECIMAL(15,2) NOT NULL,
            l_extendedprice DECIMAL(15,2) NOT NULL,
            l_discount DECIMAL(15,2) NOT NULL,
            l_tax DECIMAL(15,2) NOT NULL,
            l_returnflag CHAR(1) NOT NULL,
            l_linestatus CHAR(1) NOT NULL,
            l_shipdate DATE NOT NULL,
            l_commitdate DATE NOT NULL,
            l_receiptdate DATE NOT NULL,
            l_shipinstruct CHAR(25) NOT NULL,
            l_shipmode CHAR(10) NOT NULL,
            l_comment VARCHAR(44) NOT NULL,
            PRIMARY KEY (l_orderkey, l_linenumber),
            SHARD KEY (l_orderkey, l_linenumber),
            KEY idx_shipdate (l_shipdate)
        ) ENGINE=COLUMNSTORE
    """)

def create_tpc_e_tables(cursor):
    """Create TPC-E specific tables"""
    print("Creating TPC-E tables...")

    # TPC-E Broker
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_e_broker (
            b_id BIGINT NOT NULL PRIMARY KEY,
            b_name VARCHAR(100) NOT NULL,
            b_num_trades INT,
            b_status CHAR(4),
            SHARD KEY (b_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-E Customer Account
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_e_customer_account (
            ca_id BIGINT NOT NULL PRIMARY KEY,
            ca_b_id BIGINT NOT NULL,
            ca_c_id BIGINT NOT NULL,
            ca_name VARCHAR(50),
            ca_tax_st TINYINT,
            ca_bal DECIMAL(12,2),
            SHARD KEY (ca_id),
            KEY idx_broker (ca_b_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-E Customer
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_e_customer (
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
            SHARD KEY (c_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-E Security
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_e_security (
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
            SHARD KEY (s_symb)
        ) ENGINE=ROWSTORE
    """)

    # TPC-E Trade
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_e_trade (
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
            SHARD KEY (t_id),
            KEY idx_symbol (t_s_symb),
            KEY idx_account (t_ca_id),
            KEY idx_timestamp (t_dts)
        ) ENGINE=ROWSTORE
    """)

    # TPC-E Last Trade
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_e_last_trade (
            lt_s_symb CHAR(15) NOT NULL PRIMARY KEY,
            lt_dts TIMESTAMP,
            lt_price DECIMAL(8,2),
            lt_open_price DECIMAL(8,2),
            lt_vol INT,
            SHARD KEY (lt_s_symb)
        ) ENGINE=ROWSTORE
    """)

    # TPC-E Market Watch
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_e_market_watch (
            mw_wl_id BIGINT,
            mw_s_symb CHAR(15),
            mw_date_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            mw_price DECIMAL(8,2),
            mw_volume INT,
            SHARD KEY (mw_wl_id, mw_s_symb),
            KEY idx_symbol_time (mw_s_symb, mw_date_time)
        ) ENGINE=ROWSTORE
    """)

def create_tpc_iot_tables(cursor):
    """Create TPC-IoT specific tables"""
    print("Creating TPC-IoT tables...")

    # TPC-IoT Device Types
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_iot_device_types (
            dev_type_id INT NOT NULL PRIMARY KEY,
            type_name VARCHAR(50),
            type_description TEXT,
            manufacturer VARCHAR(100),
            model VARCHAR(50),
            SHARD KEY (dev_type_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-IoT Locations
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_iot_locations (
            location_id INT NOT NULL PRIMARY KEY,
            location_name VARCHAR(100),
            latitude DECIMAL(10,8),
            longitude DECIMAL(11,8),
            altitude DECIMAL(8,2),
            city VARCHAR(50),
            country VARCHAR(50),
            SHARD KEY (location_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-IoT Devices
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_iot_devices (
            dev_id INT NOT NULL PRIMARY KEY,
            dev_type_id INT,
            location_id INT,
            dev_name VARCHAR(100),
            installation_date DATE,
            status VARCHAR(20),
            firmware_version VARCHAR(20),
            SHARD KEY (dev_id),
            KEY idx_type (dev_type_id),
            KEY idx_location (location_id)
        ) ENGINE=ROWSTORE
    """)

    # TPC-IoT Sensor Data (Time Series)
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_iot_sensor_data (
            sd_id BIGINT NOT NULL AUTO_INCREMENT,
            sd_device_id INT NOT NULL,
            sd_timestamp TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
            sd_metric_type VARCHAR(50),
            sd_value DECIMAL(15,6),
            sd_unit VARCHAR(20),
            sd_quality DECIMAL(3,2),
            PRIMARY KEY (sd_device_id, sd_timestamp, sd_id),
            SHARD KEY (sd_device_id),
            KEY idx_timestamp (sd_timestamp),
            KEY idx_metric (sd_metric_type)
        ) ENGINE=COLUMNSTORE
    """)

    # TPC-IoT Device Events
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_iot_device_events (
            event_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            device_id INT NOT NULL,
            event_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            event_type VARCHAR(50),
            event_severity VARCHAR(10),
            event_message TEXT,
            resolved_timestamp TIMESTAMP NULL,
            SHARD KEY (event_id),
            KEY idx_device (device_id),
            KEY idx_timestamp (event_timestamp),
            KEY idx_severity (event_severity)
        ) ENGINE=ROWSTORE
    """)

    # TPC-IoT Aggregated Metrics
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_iot_metrics_hourly (
            device_id INT NOT NULL,
            hour_timestamp TIMESTAMP NOT NULL,
            metric_type VARCHAR(50),
            min_value DECIMAL(15,6),
            max_value DECIMAL(15,6),
            avg_value DECIMAL(15,6),
            sum_value DECIMAL(20,6),
            count_readings INT,
            PRIMARY KEY (device_id, hour_timestamp, metric_type),
            SHARD KEY (device_id, hour_timestamp),
            KEY idx_hour (hour_timestamp),
            KEY idx_metric (metric_type)
        ) ENGINE=COLUMNSTORE
    """)

def create_tpc_di_tables(cursor):
    """Create TPC-DI specific tables"""
    print("Creating TPC-DI tables...")

    # TPC-DI Batch Control
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_di_batch_control (
            bc_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            bc_batch_number INT,
            bc_batch_date DATE,
            bc_status VARCHAR(20),
            bc_phase VARCHAR(20),
            bc_start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            bc_end_time TIMESTAMP NULL,
            bc_records_processed INT,
            bc_records_failed INT,
            SHARD KEY (bc_id),
            KEY idx_batch_date (bc_batch_date),
            KEY idx_status (bc_status)
        ) ENGINE=ROWSTORE
    """)

    # TPC-DI Staging Customer
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_di_staging_customer (
            sc_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            sc_batch_id INT,
            sc_customer_id BIGINT,
            sc_tax_id VARCHAR(20),
            sc_status CHAR(10),
            sc_last_name VARCHAR(30),
            sc_first_name VARCHAR(30),
            sc_middle_initial CHAR(1),
            sc_gender CHAR(1),
            sc_tier TINYINT,
            sc_dob DATE,
            sc_address_line1 VARCHAR(80),
            sc_address_line2 VARCHAR(80),
            sc_postal_code VARCHAR(12),
            sc_city VARCHAR(25),
            sc_state_prov VARCHAR(20),
            sc_country VARCHAR(24),
            sc_phone1 VARCHAR(30),
            sc_phone2 VARCHAR(30),
            sc_phone3 VARCHAR(30),
            sc_email1 VARCHAR(50),
            sc_email2 VARCHAR(50),
            sc_national_tx_id VARCHAR(4),
            sc_local_tx_id VARCHAR(4),
            SHARD KEY (sc_id),
            KEY idx_batch (sc_batch_id),
            KEY idx_customer (sc_customer_id)
        ) ENGINE=COLUMNSTORE
    """)

    # TPC-DI Data Quality
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_di_data_quality (
            dq_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            dq_batch_id INT,
            dq_table_name VARCHAR(50),
            dq_test_name VARCHAR(50),
            dq_test_result VARCHAR(10),
            dq_error_count INT,
            dq_test_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            dq_description TEXT,
            SHARD KEY (dq_id),
            KEY idx_batch (dq_batch_id),
            KEY idx_table (dq_table_name),
            KEY idx_result (dq_test_result)
        ) ENGINE=ROWSTORE
    """)

    # TPC-DI ETL Log
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_di_etl_log (
            log_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            log_batch_id INT,
            log_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            log_level VARCHAR(10),
            log_component VARCHAR(50),
            log_message TEXT,
            log_duration_ms INT,
            SHARD KEY (log_id),
            KEY idx_batch (log_batch_id),
            KEY idx_timestamp (log_timestamp),
            KEY idx_level (log_level)
        ) ENGINE=COLUMNSTORE
    """)

    # TPC-DI Transformation Rules
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tpc_di_transform_rules (
            rule_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            rule_name VARCHAR(100),
            rule_type VARCHAR(20),
            source_table VARCHAR(50),
            target_table VARCHAR(50),
            rule_logic TEXT,
            rule_status VARCHAR(10),
            created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            SHARD KEY (rule_id),
            KEY idx_type (rule_type),
            KEY idx_status (rule_status)
        ) ENGINE=ROWSTORE
    """)

def main():
    print("🚀 Creating Benchmark-Specific Table Sets")
    print("=" * 60)

    conn = get_connection()
    cursor = conn.cursor()

    try:
        # Drop existing conflicting tables first
        print("Dropping existing tables to avoid conflicts...")
        tables_to_drop = [
            'warehouses', 'districts', 'customers', 'stock', 'orders', 'order_items',
            'new_orders', 'history', 'nations', 'regions', 'suppliers', 'products',
            'part_suppliers', 'devices', 'device_types', 'locations', 'sensor_data',
            'device_events', 'batch_control', 'staging_customer', 'users'
        ]

        for table in tables_to_drop:
            try:
                cursor.execute(f"DROP TABLE IF EXISTS {table}")
                print(f"  ✓ Dropped {table}")
            except Exception as e:
                print(f"  - Could not drop {table}: {e}")

        conn.commit()
        print()

        # Create benchmark-specific tables
        create_tpc_c_tables(cursor)
        conn.commit()
        print("  ✅ TPC-C tables created")

        create_tpc_h_tables(cursor)
        conn.commit()
        print("  ✅ TPC-H tables created")

        create_tpc_e_tables(cursor)
        conn.commit()
        print("  ✅ TPC-E tables created")

        create_tpc_iot_tables(cursor)
        conn.commit()
        print("  ✅ TPC-IoT tables created")

        create_tpc_di_tables(cursor)
        conn.commit()
        print("  ✅ TPC-DI tables created")

        # Verify tables created
        cursor.execute("""
            SELECT TABLE_NAME, ENGINE
            FROM INFORMATION_SCHEMA.TABLES
            WHERE TABLE_SCHEMA = 'benchmark_db'
            AND TABLE_NAME LIKE 'tpc_%'
            ORDER BY TABLE_NAME
        """)

        print("\n📊 Created Tables:")
        for table_name, engine in cursor.fetchall():
            print(f"  {table_name:<35} | {engine}")

        print(f"\n✅ Successfully created all benchmark-specific tables!")

    except Exception as e:
        print(f"❌ Error: {e}")
        conn.rollback()
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    main()