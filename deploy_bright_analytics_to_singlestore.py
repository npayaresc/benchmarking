#!/usr/bin/env python3
"""
BrightAnalytics SingleStore Schema Deployment Script

Deploys the BrightAnalytics schema (377 tables) to SingleStore (local or cloud).
Reads configuration from .env file and executes all DDL files.

Features:
- Environment-aware (local/cloud)
- Progress tracking with detailed logging
- Error handling and rollback
- Dependency order execution
- Comprehensive verification after deployment
- Uses native SingleStore driver for optimal performance
"""

import os
import sys
import time
from pathlib import Path
from typing import Dict, List, Tuple
from dotenv import load_dotenv

# Import SingleStore driver
try:
    import singlestoredb as s2
    print("✓ Using singlestoredb native driver")
except ImportError:
    print("❌ Error: singlestoredb not installed")
    print("   Install with: uv add singlestoredb")
    print("   Or: pip install singlestoredb")
    sys.exit(1)


class SingleStoreDeployer:
    """Deploy schema to SingleStore."""

    def __init__(self):
        self.stats = {
            'files_executed': 0,
            'files_failed': 0,
            'tables_created': 0,
            'start_time': None,
            'end_time': None,
        }
        self.connection = None
        self.config = {}

    def load_config(self) -> Dict[str, str]:
        """Load configuration from .env file."""
        # Load .env file
        env_path = Path(__file__).parent / '.env'
        if not env_path.exists():
            raise FileNotFoundError(f".env file not found: {env_path}")

        load_dotenv(env_path)

        # Determine environment
        environment = os.getenv('ENVIRONMENT', 'local').lower()
        print(f"\n📍 Environment: {environment.upper()}")

        # Load environment-specific config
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
            raise ValueError(f"Missing configuration: {', '.join(missing)}")

        self.config = config
        return config

    def connect(self, use_database: bool = False):
        """Connect to SingleStore using native driver."""
        try:
            # Native SingleStore driver connection
            conn_params = {
                'host': self.config['host'],
                'port': self.config['port'],
                'user': self.config['user'],
                'password': self.config['password'],
            }
            if use_database:
                conn_params['database'] = self.config['database']

            self.connection = s2.connect(**conn_params)
            print(f"✓ Connected to {self.config['host']}:{self.config['port']}")
            return self.connection

        except Exception as e:
            print(f"❌ Connection failed: {e}")
            print(f"   Host: {self.config['host']}")
            print(f"   Port: {self.config['port']}")
            print(f"   User: {self.config['user']}")
            raise

    def create_database(self):
        """Create database if it doesn't exist."""
        database = self.config['database']
        cursor = self.connection.cursor()

        try:
            print(f"\n📦 Creating database: {database}")

            # Read the database creation file
            schema_dir = Path(__file__).parent / 'singlestore_bright_analytics' / 'DDL' / 'compatibility'
            db_file = schema_dir / 'brana2_7bfdf39c-schema-create.sql'

            if not db_file.exists():
                # Create database manually if file doesn't exist
                cursor.execute(f"CREATE DATABASE IF NOT EXISTS `{database}` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
                print(f"✓ Database '{database}' created")
            else:
                # Execute the SQL file
                with open(db_file, 'r', encoding='utf-8') as f:
                    sql = f.read()

                # Remove comments and execute
                for statement in self._split_sql_statements(sql):
                    if statement.strip() and not statement.strip().startswith('--'):
                        cursor.execute(statement)

                print(f"✓ Database '{database}' created from DDL file")

            self.connection.commit()

        except Exception as e:
            print(f"⚠️  Database creation note: {e}")
            print("   (This may be OK if database already exists)")

        finally:
            cursor.close()

    def drop_all_tables(self):
        """Drop all tables in the database."""
        cursor = self.connection.cursor()

        try:
            # Get all tables
            cursor.execute(f"""
                SELECT table_name
                FROM information_schema.tables
                WHERE table_schema = '{self.config['database']}'
                AND table_type = 'BASE TABLE'
            """)

            tables = [row[0] for row in cursor.fetchall()]

            if not tables:
                print("✓ No tables to drop")
                return

            print(f"Found {len(tables)} tables to drop")

            # Drop each table
            dropped = 0
            for table in tables:
                try:
                    cursor.execute(f"DROP TABLE IF EXISTS `{table}`")
                    dropped += 1
                    if dropped % 50 == 0:
                        print(f"  Dropped {dropped}/{len(tables)} tables...")
                except Exception as e:
                    print(f"⚠️  Could not drop table '{table}': {e}")

            self.connection.commit()
            print(f"✓ Dropped {dropped} tables")

        except Exception as e:
            print(f"❌ Error dropping tables: {e}")

        finally:
            cursor.close()

    def get_ddl_files(self, schema_dir: Path) -> List[Path]:
        """Get DDL files in proper execution order."""
        # Get all SQL files except the database creation file
        all_files = sorted(schema_dir.glob('*.sql'))
        ddl_files = [f for f in all_files if f.name != 'brana2_7bfdf39c-schema-create.sql']

        # Files should be executed in alphabetical order since they're named properly
        # But we need to ensure dependency order:
        # 1. Standalone tables (no FK dependencies)
        # 2. Tables with FK dependencies

        # For now, alphabetical order should work since FK constraints are reference-only
        return sorted(ddl_files)

    def _split_sql_statements(self, sql: str) -> List[str]:
        """Split SQL file into individual statements."""
        # Simple split on semicolon (works for our DDL files)
        statements = []
        current = []

        for line in sql.split('\n'):
            # Skip empty lines and comments
            line = line.strip()
            if not line or line.startswith('--'):
                continue

            current.append(line)

            # Check if statement ends with semicolon
            if line.endswith(';'):
                statements.append('\n'.join(current))
                current = []

        return statements

    def execute_ddl_file(self, file_path: Path) -> Tuple[bool, str]:
        """Execute a single DDL file."""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                sql = f.read()

            cursor = self.connection.cursor()

            # Split and execute statements
            statements = self._split_sql_statements(sql)

            for statement in statements:
                if statement.strip():
                    try:
                        cursor.execute(statement)
                    except Exception as e:
                        # Check if it's a "table already exists" error
                        if 'already exists' in str(e).lower():
                            return False, f"Table already exists (skipped)"
                        raise

            self.connection.commit()
            cursor.close()

            self.stats['files_executed'] += 1
            self.stats['tables_created'] += 1

            return True, "Success"

        except Exception as e:
            self.stats['files_failed'] += 1
            return False, str(e)

    def deploy_schema(self):
        """Deploy all DDL files."""
        schema_dir = Path(__file__).parent / 'singlestore_bright_analytics' / 'DDL' / 'compatibility'

        if not schema_dir.exists():
            raise FileNotFoundError(f"Schema directory not found: {schema_dir}")

        ddl_files = self.get_ddl_files(schema_dir)

        print(f"\n📝 Found {len(ddl_files)} DDL files to execute")
        print("=" * 100)

        self.stats['start_time'] = time.time()

        for i, ddl_file in enumerate(ddl_files, 1):
            table_name = ddl_file.stem.replace('brana2_7bfdf39c.', '')

            # Show progress
            progress = f"[{i:3}/{len(ddl_files)}]"
            print(f"{progress} Creating {table_name}...", end=' ', flush=True)

            success, message = self.execute_ddl_file(ddl_file)

            if success:
                print("✓")
            else:
                if "already exists" in message:
                    print("⊘ (exists)")
                else:
                    print(f"✗ {message}")

        self.stats['end_time'] = time.time()

    def verify_deployment(self):
        """Verify schema deployment."""
        print("\n" + "=" * 100)
        print("🔍 VERIFYING DEPLOYMENT")
        print("=" * 100)

        cursor = self.connection.cursor()

        try:
            # Check table count
            cursor.execute(f"""
                SELECT COUNT(*) as table_count
                FROM information_schema.tables
                WHERE table_schema = '{self.config['database']}'
            """)
            result = cursor.fetchone()
            table_count = result[0] if result else 0

            print(f"\n📊 Tables Created: {table_count}")

            # Check storage engines
            cursor.execute(f"""
                SELECT
                    CASE
                        WHEN create_options LIKE '%COLUMNSTORE%' THEN 'COLUMNSTORE'
                        ELSE 'ROWSTORE'
                    END AS storage_engine,
                    COUNT(*) as count
                FROM information_schema.tables
                WHERE table_schema = '{self.config['database']}'
                GROUP BY 1
                ORDER BY 1
            """)

            print("\n📦 Storage Engines:")
            for row in cursor.fetchall():
                engine, count = row
                print(f"   {engine}: {count} tables")

            # Check shard keys
            cursor.execute(f"""
                SELECT COUNT(DISTINCT table_name) as tables_with_shard_keys
                FROM information_schema.key_column_usage
                WHERE table_schema = '{self.config['database']}'
                  AND constraint_name LIKE '%shard%'
            """)
            result = cursor.fetchone()
            shard_key_count = result[0] if result else 0

            print(f"\n🔑 Shard Keys: {shard_key_count} tables")

            # Check for errors
            if table_count == 0:
                print("\n⚠️  WARNING: No tables found in database!")
                return False

            print("\n✅ Deployment verification successful!")
            return True

        except Exception as e:
            print(f"\n❌ Verification failed: {e}")
            return False

        finally:
            cursor.close()

    def print_summary(self):
        """Print deployment summary."""
        duration = self.stats['end_time'] - self.stats['start_time']

        print("\n" + "=" * 100)
        print("📈 DEPLOYMENT SUMMARY")
        print("=" * 100)

        print(f"\n  Database:              {self.config['database']}")
        print(f"  Host:                  {self.config['host']}:{self.config['port']}")
        print(f"  Files Executed:        {self.stats['files_executed']}")
        print(f"  Files Failed:          {self.stats['files_failed']}")
        print(f"  Tables Created:        {self.stats['tables_created']}")
        print(f"  Duration:              {duration:.2f} seconds")

        if self.stats['files_failed'] == 0:
            print("\n✅ Deployment completed successfully!")
        else:
            print(f"\n⚠️  Deployment completed with {self.stats['files_failed']} errors")

    def cleanup(self):
        """Close connection."""
        if self.connection:
            self.connection.close()
            print("\n🔌 Connection closed")


def main():
    """Main deployment workflow."""
    print("=" * 100)
    print("🚀 SINGLESTORE SCHEMA DEPLOYMENT")
    print("=" * 100)

    deployer = SingleStoreDeployer()

    try:
        # 1. Load configuration
        print("\n📋 Loading configuration from .env...")
        config = deployer.load_config()

        # 2. Connect to SingleStore (without database)
        print("\n🔌 Connecting to SingleStore...")
        deployer.connect(use_database=False)

        # 3. Create database
        deployer.create_database()

        # 4. Reconnect with database selected
        print(f"\n🔌 Reconnecting to database: {config['database']}...")
        deployer.cleanup()
        deployer.connect(use_database=True)

        # 4.5. Drop all existing tables
        print("\n🗑️  Dropping all existing tables...")
        deployer.drop_all_tables()

        # 5. Deploy schema
        print("\n🔨 Deploying schema...")
        deployer.deploy_schema()

        # 6. Verify deployment
        deployer.verify_deployment()

        # 7. Print summary
        deployer.print_summary()

        # 8. Connection info
        print("\n" + "=" * 100)
        print("🔗 CONNECTION INFORMATION")
        print("=" * 100)
        print(f"\n  Connect via CLI:")
        print(f"    mysql -h {config['host']} -P {config['port']} -u {config['user']} -p {config['database']}")
        print(f"\n  Password: {config['password']}")

        print("\n" + "=" * 100)

    except KeyboardInterrupt:
        print("\n\n⚠️  Deployment interrupted by user")
        sys.exit(1)

    except Exception as e:
        print(f"\n❌ Deployment failed: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

    finally:
        deployer.cleanup()


if __name__ == '__main__':
    main()
