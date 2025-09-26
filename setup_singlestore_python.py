#!/usr/bin/env python3
"""
Python-based SingleStore setup script
More reliable than bash-based approach
"""

import singlestoredb as s2
import os
import time
from pathlib import Path

def setup_singlestore():
    """Setup SingleStore database with schemas and data"""

    print("="*60)
    print("SingleStore TPC Benchmark Setup (Python)")
    print("="*60)

    # Step 1: Test connection
    print("Step 1: Testing SingleStore connection...")
    try:
        conn = s2.connect(
            host='localhost',
            port=3306,
            user='root',
            password='root'
        )
        cursor = conn.cursor()
        cursor.execute("SELECT @@version_comment, @@version")
        result = cursor.fetchone()
        print(f"✓ Connected to: {result[0]}")
        print(f"  Version: {result[1]}")
        cursor.close()
        conn.close()
    except Exception as e:
        print(f"❌ Connection failed: {e}")
        print("Please ensure SingleStore container is running")
        return False

    # Step 2: Create database and schemas
    print("\nStep 2: Creating database and applying schemas...")

    try:
        # Connect and create database
        conn = s2.connect(
            host='localhost',
            port=3306,
            user='root',
            password='root'
        )
        cursor = conn.cursor()

        print("Creating benchmark_db database...")
        cursor.execute("CREATE DATABASE IF NOT EXISTS benchmark_db")
        cursor.execute("USE benchmark_db")

        # Grant privileges
        cursor.execute("GRANT ALL PRIVILEGES ON benchmark_db.* TO 'root'@'%'")
        cursor.execute("FLUSH PRIVILEGES")

        conn.commit()
        print("✓ Database created")

        # Apply schemas
        schema_files = [
            'init-singlestore/final-complete-schema.sql'
        ]

        for schema_file in schema_files:
            if os.path.exists(schema_file):
                print(f"Applying {schema_file}...")
                with open(schema_file, 'r') as f:
                    schema_sql = f.read()

                # Split by statements and execute
                statements = [stmt.strip() for stmt in schema_sql.split(';') if stmt.strip()]
                for statement in statements:
                    if statement and not statement.startswith('--'):
                        try:
                            cursor.execute(statement)
                        except Exception as e:
                            print(f"  Warning: {e}")

                conn.commit()
                print(f"✓ {schema_file} applied")
            else:
                print(f"⚠ {schema_file} not found")

        cursor.close()
        conn.close()

    except Exception as e:
        print(f"❌ Schema creation failed: {e}")
        return False

    # Step 3: Generate data
    print("\nStep 3: Generating test data...")

    # Generate base TPC data
    print("Generating base TPC data...")
    os.system("""
uv run python generate_tpc_data.py \
    --host localhost \
    --port 3306 \
    --database benchmark_db \
    --user root \
    --password root \
    --customers 2000 \
    --products 2000 \
    --orders 5000 \
    --history 10000 \
    --suppliers 50
""")

    # Generate IoT and DI data
    print("Generating IoT and DI data...")
    os.system("""
uv run python generate_iot_di_data.py \
    --host localhost \
    --port 3306 \
    --database benchmark_db \
    --user root \
    --password root \
    --iot-devices 100 \
    --sensor-readings 20000 \
    --di-batches 5 \
    --customers-per-batch 1000
""")

    # Step 4: Verify setup
    print("\nStep 4: Verifying setup...")
    try:
        conn = s2.connect(
            host='localhost',
            port=3306,
            user='root',
            password='root',
            database='benchmark_db'
        )
        cursor = conn.cursor()

        cursor.execute("""
            SELECT
                TABLE_NAME as 'Table',
                ENGINE as 'Engine',
                TABLE_ROWS as 'Rows'
            FROM information_schema.TABLES
            WHERE TABLE_SCHEMA = 'benchmark_db'
                AND TABLE_TYPE = 'BASE TABLE'
            ORDER BY TABLE_ROWS DESC
            LIMIT 15
        """)

        print("\nTop tables by row count:")
        print("-" * 40)
        for row in cursor.fetchall():
            table, engine, rows = row
            print(f"{table:<25} {engine:<12} {rows:>8}")

        cursor.close()
        conn.close()

    except Exception as e:
        print(f"❌ Verification failed: {e}")
        return False

    print("\n" + "="*60)
    print("✅ SingleStore TPC Benchmark Setup Complete!")
    print("="*60)
    print("\nConnection details:")
    print("  Host: localhost")
    print("  Port: 3306")
    print("  Database: benchmark_db")
    print("  User: root")
    print("  Password: root")
    print("\nReady to run benchmarks!")

    return True

if __name__ == "__main__":
    setup_singlestore()