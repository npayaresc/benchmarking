#!/usr/bin/env python3
"""
BrightAnalytics SingleStore Connection Test Script

Quick test to verify SingleStore connection before deploying BrightAnalytics schema.
Tests connection, checks server version, and verifies database status.
"""

import os
import sys
from pathlib import Path
from dotenv import load_dotenv

# Import SingleStore driver
try:
    import singlestoredb as s2
except ImportError:
    print("❌ Error: singlestoredb not installed")
    print("   Install with: uv add singlestoredb")
    print("   Or: pip install singlestoredb")
    sys.exit(1)


def test_connection():
    """Test connection to SingleStore."""
    # Load .env
    env_path = Path(__file__).parent / '.env'
    if not env_path.exists():
        print(f"❌ .env file not found: {env_path}")
        sys.exit(1)

    load_dotenv(env_path)

    # Get environment
    environment = os.getenv('ENVIRONMENT', 'local').lower()
    print("=" * 80)
    print(f"🔍 TESTING {environment.upper()} SINGLESTORE CONNECTION")
    print("=" * 80)

    # Load config
    if environment == 'cloud':
        prefix = 'CLOUD_SINGLESTORE'
    else:
        prefix = 'LOCAL_SINGLESTORE'

    config = {
        'host': os.getenv(f'{prefix}_HOST'),
        'port': int(os.getenv(f'{prefix}_PORT', '3306')),
        'user': os.getenv(f'{prefix}_USER'),
        'password': os.getenv(f'{prefix}_PASSWORD'),
        'database': os.getenv(f'{prefix}_DATABASE'),
    }

    # Validate config
    missing = [k for k, v in config.items() if not v]
    if missing:
        print(f"❌ Missing configuration: {', '.join(missing)}")
        return False

    # Display config (mask password)
    print("\n📋 Configuration:")
    print(f"   Host:     {config['host']}")
    print(f"   Port:     {config['port']}")
    print(f"   User:     {config['user']}")
    print(f"   Password: {'*' * len(config['password'])}")
    print(f"   Database: {config['database']}")

    # Test connection
    try:
        print("\n🔌 Connecting to SingleStore...", end=' ', flush=True)

        conn = s2.connect(
            host=config['host'],
            port=config['port'],
            user=config['user'],
            password=config['password']
        )
        print("✓")

        # Test query
        cursor = conn.cursor()
        cursor.execute("SELECT VERSION() as version, @@version_comment as comment")
        result = cursor.fetchone()

        print(f"\n✅ Connection successful!")
        print(f"\n📊 Server Information:")
        print(f"   Version:     {result[0]}")
        print(f"   Type:        {result[1]}")

        # Check if database exists
        print(f"\n📦 Checking database '{config['database']}'...", end=' ', flush=True)
        cursor.execute(f"SHOW DATABASES LIKE '{config['database']}'")
        db_exists = cursor.fetchone() is not None

        if db_exists:
            print("✓ EXISTS")

            # Get table count
            cursor.execute(f"""
                SELECT COUNT(*)
                FROM information_schema.tables
                WHERE table_schema = '{config['database']}'
            """)
            table_count = cursor.fetchone()[0]

            print(f"   Tables:      {table_count}")

            if table_count > 0:
                # Get storage engine breakdown
                cursor.execute(f"""
                    SELECT
                        CASE
                            WHEN create_options LIKE '%COLUMNSTORE%' THEN 'COLUMNSTORE'
                            ELSE 'ROWSTORE'
                        END AS engine,
                        COUNT(*) as count
                    FROM information_schema.tables
                    WHERE table_schema = '{config['database']}'
                    GROUP BY 1
                """)

                print(f"\n   Storage Engines:")
                for row in cursor.fetchall():
                    engine, count = row
                    print(f"     {engine}: {count}")

                print(f"\n⚠️  Database already exists with {table_count} tables!")
                print(f"   Deployment will skip existing tables.")
            else:
                print(f"\n   Database is empty - ready for deployment")

        else:
            print("✗ NOT FOUND")
            print(f"   Will be created during deployment")

        cursor.close()
        conn.close()

        print("\n" + "=" * 80)
        print("✅ ALL CHECKS PASSED - READY FOR DEPLOYMENT")
        print("=" * 80)
        print("\nNext steps:")
        print("  1. Review the schema files in: singlestore_bright_analytics/DDL/compatibility/")
        print("  2. Run deployment: uv run python deploy_bright_analytics_to_singlestore.py")
        print()

        return True

    except Exception as e:
        print(f"\n❌ Connection failed: {e}")
        print("\n📝 Troubleshooting:")
        print("  1. Check your .env file configuration")
        print("  2. Verify network connectivity to SingleStore")
        print("  3. Confirm credentials are correct")
        print("  4. Check firewall rules")
        print("  5. For cloud: Ensure IP whitelist is configured")
        print()
        return False


if __name__ == '__main__':
    success = test_connection()
    sys.exit(0 if success else 1)
