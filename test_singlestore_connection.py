#!/usr/bin/env python3
"""Test SingleStore connection and detect database type"""

import mysql.connector
from database_adapter import DatabaseAdapter, DatabaseType

def test_connection():
    """Test connection to SingleStore"""

    print("Testing SingleStore connection...")

    try:
        # Connect to SingleStore
        conn = mysql.connector.connect(
            host='localhost',
            port=3306,
            user='root',
            password='root'
        )

        cursor = conn.cursor()

        # Check version
        cursor.execute("SELECT @@version_comment, @@version")
        result = cursor.fetchone()
        print(f"✓ Connected successfully!")
        print(f"  Version Comment: {result[0]}")
        print(f"  Version: {result[1]}")

        # Detect database type
        db_type = DatabaseAdapter.detect_database_type(conn)
        print(f"  Detected Type: {db_type.value.upper()}")

        # Check if benchmark_db exists
        cursor.execute("SHOW DATABASES LIKE 'benchmark_db'")
        if cursor.fetchone():
            print("✓ benchmark_db database exists")

            # Check table count
            cursor.execute("""
                SELECT COUNT(*)
                FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = 'benchmark_db'
            """)
            table_count = cursor.fetchone()[0]
            print(f"  Tables in benchmark_db: {table_count}")
        else:
            print("⚠ benchmark_db database does not exist yet")
            print("  Run: ./setup_singlestore.sh to create and populate it")

        cursor.close()
        conn.close()

        return True

    except mysql.connector.Error as err:
        print(f"❌ Connection failed: {err}")
        print("\nTroubleshooting:")
        print("1. Is SingleStore container running?")
        print("2. Check port 3306 is available")
        print("3. Try: docker ps | grep singlestore")
        return False

if __name__ == "__main__":
    test_connection()