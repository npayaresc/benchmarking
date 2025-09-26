#!/usr/bin/env python3

import mysql.connector
import sys

def verify_database():
    """Verify the TPC database setup"""

    config = {
        'host': 'localhost',
        'port': 3307,
        'database': 'benchmark_db',
        'user': 'benchmark_user',
        'password': 'benchmark_pass'
    }

    try:
        print("Connecting to MySQL...")
        conn = mysql.connector.connect(**config)
        cursor = conn.cursor()

        print("✓ Connected to MySQL")

        # Check all required tables
        required_tables = [
            'users', 'products', 'orders', 'order_items', 'benchmark_logs',
            'warehouses', 'districts', 'customers', 'stock', 'history',
            'new_orders', 'regions', 'nations', 'suppliers', 'part_suppliers'
        ]

        cursor.execute("""
            SELECT TABLE_NAME, TABLE_ROWS
            FROM information_schema.TABLES
            WHERE TABLE_SCHEMA = 'benchmark_db'
        """)

        existing_tables = {}
        for table_name, row_count in cursor.fetchall():
            existing_tables[table_name] = row_count or 0

        print("\nTable Status:")
        print("-" * 50)

        all_good = True
        for table in required_tables:
            if table in existing_tables:
                status = "✓"
                rows = existing_tables[table]
            else:
                status = "✗"
                rows = 0
                all_good = False

            print(f"{status} {table:<20} {rows:>10} rows")

        print("-" * 50)

        if all_good:
            print("\n✅ All required tables exist!")

            # Check data volumes
            cursor.execute("SELECT COUNT(*) FROM customers")
            customer_count = cursor.fetchone()[0]

            cursor.execute("SELECT COUNT(*) FROM products")
            product_count = cursor.fetchone()[0]

            cursor.execute("SELECT COUNT(*) FROM orders")
            order_count = cursor.fetchone()[0]

            print("\nData Volume Summary:")
            print(f"  Customers: {customer_count:,}")
            print(f"  Products:  {product_count:,}")
            print(f"  Orders:    {order_count:,}")

            if customer_count >= 1000 and product_count >= 1000 and order_count >= 5000:
                print("\n✅ Sufficient data for benchmarking!")
            else:
                print("\n⚠️  Consider generating more data for realistic benchmarks")
                print("    Run: uv run python generate_tpc_data.py")
        else:
            print("\n❌ Some tables are missing!")
            print("   Run: ./setup_tpc.sh to complete setup")

        cursor.close()
        conn.close()

    except mysql.connector.Error as err:
        print(f"❌ MySQL Error: {err}")
        print("\nTroubleshooting:")
        print("1. Is Docker running? Check: docker ps")
        print("2. Is MySQL container running? Check: docker compose ps")
        print("3. Run setup script: ./setup_tpc.sh")
        sys.exit(1)
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    verify_database()