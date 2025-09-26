#!/usr/bin/env python3
"""
Convert OLTP tables to ROWSTORE for optimal performance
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

def convert_table_to_rowstore(cursor, conn, table_name):
    """Convert a table from COLUMNSTORE to ROWSTORE"""
    try:
        print(f'Converting {table_name} to ROWSTORE...')

        # Get current table structure
        cursor.execute(f'SHOW CREATE TABLE {table_name}')
        create_sql = cursor.fetchone()[1]

        # Create ROWSTORE version by replacing with CREATE ROWSTORE TABLE
        temp_table = f'{table_name}_temp_rowstore'
        new_create_sql = create_sql.replace(
            f'CREATE TABLE `{table_name}`',
            f'CREATE ROWSTORE TABLE `{temp_table}`'
        )

        # Remove SORT KEY lines (they force COLUMNSTORE)
        lines = new_create_sql.split('\n')
        filtered_lines = []
        for line in lines:
            if 'SORT KEY' not in line:
                filtered_lines.append(line)
        new_create_sql = '\n'.join(filtered_lines)

        # Create new ROWSTORE table
        cursor.execute(new_create_sql)

        # Copy data from old table to new table
        cursor.execute(f'INSERT INTO {temp_table} SELECT * FROM {table_name}')

        # Drop old table and rename new one
        cursor.execute(f'DROP TABLE {table_name}')
        cursor.execute(f'ALTER TABLE {temp_table} RENAME TO {table_name}')

        conn.commit()
        print(f'  ✓ {table_name} converted to ROWSTORE')
        return True

    except Exception as e:
        print(f'  ❌ Error converting {table_name}: {e}')
        conn.rollback()
        return False

def main():
    print('🔄 Converting OLTP Tables to ROWSTORE for Performance')
    print('=' * 60)

    conn = get_connection()
    cursor = conn.cursor()

    # Tables that should be ROWSTORE for OLTP performance
    rowstore_tables = [
        # TPC-C OLTP tables (all should be ROWSTORE)
        'tpc_c_customers', 'tpc_c_districts', 'tpc_c_history', 'tpc_c_items',
        'tpc_c_new_orders', 'tpc_c_order_lines', 'tpc_c_orders', 'tpc_c_stock', 'tpc_c_warehouses',

        # TPC-E OLTP trading tables (all should be ROWSTORE)
        'tpc_e_broker', 'tpc_e_customer', 'tpc_e_customer_account', 'tpc_e_last_trade',
        'tpc_e_market_watch', 'tpc_e_security', 'tpc_e_trade',

        # TPC-IoT OLTP device management tables (should be ROWSTORE)
        'tpc_iot_device_events', 'tpc_iot_device_types', 'tpc_iot_devices', 'tpc_iot_locations'
    ]

    successful_conversions = 0
    total_tables = len(rowstore_tables)

    for table in rowstore_tables:
        if convert_table_to_rowstore(cursor, conn, table):
            successful_conversions += 1

    print(f'\n📊 Conversion Results:')
    print(f'  Successfully converted: {successful_conversions}/{total_tables} tables')

    # Verify the changes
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

    cursor.close()
    conn.close()

    print(f'\n✅ Conversion complete! TPC-C and TPC-IoT tables are now ROWSTORE for optimal OLTP performance.')

if __name__ == "__main__":
    main()