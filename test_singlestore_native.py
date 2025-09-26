#!/usr/bin/env python3
"""Test SingleStore native driver"""

import singlestoredb as s2
import mysql.connector

def test_native_driver():
    """Test SingleStore native driver connection"""

    print("Testing SingleStore native driver...")

    try:
        # Test native driver
        print("\n1. Testing singlestoredb driver:")
        conn_native = s2.connect(
            host='localhost',
            port=3306,
            user='root',
            password='root'
        )

        cursor = conn_native.cursor()
        cursor.execute("SELECT @@version_comment, CONNECTION_ID()")
        result = cursor.fetchone()
        print(f"   ✓ Connected with native driver!")
        print(f"   Version: {result[0]}")
        print(f"   Connection ID: {result[1]}")

        cursor.close()
        conn_native.close()

        # Compare with mysql.connector
        print("\n2. Testing mysql.connector driver:")
        conn_mysql = mysql.connector.connect(
            host='localhost',
            port=3306,
            user='root',
            password='root'
        )

        cursor = conn_mysql.cursor()
        cursor.execute("SELECT @@version_comment, CONNECTION_ID()")
        result = cursor.fetchone()
        print(f"   ✓ Connected with MySQL connector!")
        print(f"   Version: {result[0]}")
        print(f"   Connection ID: {result[1]}")

        cursor.close()
        conn_mysql.close()

        print("\n✅ Both drivers work correctly with SingleStore!")
        return True

    except Exception as e:
        print(f"❌ Error: {e}")
        return False

if __name__ == "__main__":
    test_native_driver()