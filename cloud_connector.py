#!/usr/bin/env python3
"""
SingleStore Cloud Connection Manager
Handles connectivity and configuration for both local and cloud instances
"""

import os
import sys
from dotenv import load_dotenv
import singlestoredb as s2
import argparse
from pathlib import Path

class SingleStoreConnector:
    def __init__(self, environment='cloud'):
        """Initialize connector with environment settings"""
        # Load environment variables
        env_path = Path(__file__).parent / '.env'
        load_dotenv(env_path)

        self.environment = environment
        self.config = self._get_config(environment)

    def _get_config(self, env):
        """Get configuration based on environment"""
        if env == 'cloud':
            return {
                'host': os.getenv('CLOUD_SINGLESTORE_HOST'),
                'port': int(os.getenv('CLOUD_SINGLESTORE_PORT', 3306)),
                'user': os.getenv('CLOUD_SINGLESTORE_USER'),
                'password': os.getenv('CLOUD_SINGLESTORE_PASSWORD'),
                'database': os.getenv('CLOUD_SINGLESTORE_DATABASE')
            }
        elif env == 'local':
            return {
                'host': os.getenv('LOCAL_SINGLESTORE_HOST'),
                'port': int(os.getenv('LOCAL_SINGLESTORE_PORT', 3306)),
                'user': os.getenv('LOCAL_SINGLESTORE_USER'),
                'password': os.getenv('LOCAL_SINGLESTORE_PASSWORD'),
                'database': os.getenv('LOCAL_SINGLESTORE_DATABASE')
            }
        else:
            raise ValueError(f"Unknown environment: {env}")

    def test_connection(self):
        """Test connection to SingleStore"""
        print(f"Testing connection to SingleStore {self.environment.upper()}...")
        print(f"Host: {self.config['host']}")
        print(f"Port: {self.config['port']}")
        print(f"Database: {self.config['database']}")
        print(f"User: {self.config['user']}")

        try:
            conn = s2.connect(
                host=self.config['host'],
                port=self.config['port'],
                user=self.config['user'],
                password=self.config['password'],
                database=self.config['database']
            )
            cursor = conn.cursor()

            # Test basic connectivity
            cursor.execute("SELECT @@version_comment, @@version")
            result = cursor.fetchone()
            print(f"✅ Connected successfully!")
            print(f"   Version: {result[0]} - {result[1]}")

            # Check database
            cursor.execute("SELECT DATABASE()")
            db_result = cursor.fetchone()
            print(f"   Current database: {db_result[0]}")

            # List tables
            cursor.execute("SHOW TABLES")
            tables = cursor.fetchall()
            print(f"   Tables in database: {len(tables)}")
            if tables:
                print("   Available tables:")
                for table in sorted(tables[:10]):  # Show first 10 tables
                    print(f"     - {table[0]}")
                if len(tables) > 10:
                    print(f"     ... and {len(tables) - 10} more")

            cursor.close()
            conn.close()
            return True

        except Exception as e:
            print(f"❌ Connection failed: {e}")
            return False

    def get_connection(self):
        """Get a connection object"""
        return s2.connect(
            host=self.config['host'],
            port=self.config['port'],
            user=self.config['user'],
            password=self.config['password'],
            database=self.config['database']
        )

    def create_database_if_not_exists(self):
        """Create database if it doesn't exist"""
        print(f"Ensuring database '{self.config['database']}' exists...")

        try:
            # Connect without specifying database
            conn = s2.connect(
                host=self.config['host'],
                port=self.config['port'],
                user=self.config['user'],
                password=self.config['password']
            )
            cursor = conn.cursor()

            # Create database
            cursor.execute(f"CREATE DATABASE IF NOT EXISTS {self.config['database']}")
            cursor.execute(f"USE {self.config['database']}")

            print(f"✅ Database '{self.config['database']}' ready")

            cursor.close()
            conn.close()
            return True

        except Exception as e:
            print(f"❌ Database creation failed: {e}")
            return False

    def get_benchmark_args(self):
        """Get command line arguments for benchmark scripts"""
        return [
            '--db-type', 'singlestore',
            '--host', self.config['host'],
            '--port', str(self.config['port']),
            '--database', self.config['database'],
            '--user', self.config['user'],
            '--password', self.config['password']
        ]

def main():
    parser = argparse.ArgumentParser(description='SingleStore Cloud Connection Manager')
    parser.add_argument('--env', choices=['local', 'cloud'], default='cloud',
                        help='Environment to connect to')
    parser.add_argument('--test', action='store_true',
                        help='Test connection')
    parser.add_argument('--create-db', action='store_true',
                        help='Create database if it doesn\'t exist')
    parser.add_argument('--show-config', action='store_true',
                        help='Show current configuration')

    args = parser.parse_args()

    connector = SingleStoreConnector(args.env)

    if args.show_config:
        print(f"Current configuration ({args.env}):")
        for key, value in connector.config.items():
            if key == 'password':
                print(f"  {key}: {'*' * len(str(value))}")
            else:
                print(f"  {key}: {value}")
        return

    if args.create_db:
        if not connector.create_database_if_not_exists():
            sys.exit(1)

    if args.test:
        if not connector.test_connection():
            sys.exit(1)

    if not args.test and not args.create_db and not args.show_config:
        # Default behavior - test connection
        connector.test_connection()

if __name__ == "__main__":
    main()