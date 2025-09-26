#!/usr/bin/env python3
"""
Database adapter for MySQL and SingleStore compatibility
Provides optimized configurations and query patterns for each database
"""

import mysql.connector
from enum import Enum
from typing import Dict, Any, Optional, Tuple
import time

# Try to import SingleStore native driver for better performance
try:
    import singlestoredb as s2
    SINGLESTORE_NATIVE = True
except ImportError:
    SINGLESTORE_NATIVE = False

class DatabaseType(Enum):
    MYSQL = "mysql"
    SINGLESTORE = "singlestore"

class DatabaseAdapter:
    """Adapter class to handle differences between MySQL and SingleStore"""

    def __init__(self, db_type: DatabaseType, host='localhost', port=3306,
                 database='benchmark_db', user='root', password='root'):
        self.db_type = db_type
        self.config = {
            'host': host,
            'port': port,
            'database': database,
            'user': user,
            'password': password,
            'autocommit': False
        }

        # SingleStore-specific connection optimizations
        if db_type == DatabaseType.SINGLESTORE:
            self.config.update({
                'pool_size': 20,  # Higher pool size for SingleStore
                'pool_reset_session': False,  # Avoid session reset overhead
                'use_pure': False,  # Use C extension for better performance
                'allow_local_infile': True,  # For bulk loading
            })
        else:
            # MySQL-specific settings
            self.config.update({
                'pool_size': 10,
                'use_pure': True,
            })

    def get_connection(self):
        """Get a database connection with appropriate settings"""

        # Use native SingleStore driver if available and appropriate
        if self.db_type == DatabaseType.SINGLESTORE and SINGLESTORE_NATIVE:
            try:
                # Use SingleStore native driver for better performance
                conn = s2.connect(
                    host=self.config['host'],
                    port=self.config['port'],
                    database=self.config['database'],
                    user=self.config['user'],
                    password=self.config['password'],
                    autocommit=False,
                    results_format='tuples'  # Compatible with mysql.connector format
                )
                return conn
            except:
                # Fall back to MySQL connector
                pass

        # Use MySQL connector (works for both MySQL and SingleStore)
        conn = mysql.connector.connect(**self.config)

        # Set SingleStore-specific session variables for optimal performance
        if self.db_type == DatabaseType.SINGLESTORE:
            cursor = conn.cursor()
            try:
                # Optimize for batch operations
                cursor.execute("SET SESSION sql_select_limit = 1000000")
                cursor.execute("SET SESSION compile_only = OFF")
                # Enable query parallelism
                cursor.execute("SET SESSION resource_pool = default")
            except:
                pass  # Some settings might not be available in all versions
            finally:
                cursor.close()

        return conn

    def get_schema_prefix(self) -> str:
        """Get database-specific schema file prefix"""
        return "singlestore" if self.db_type == DatabaseType.SINGLESTORE else "mysql"

    def get_table_options(self) -> str:
        """Get database-specific table creation options"""
        if self.db_type == DatabaseType.SINGLESTORE:
            return ""  # Will be specified per table type
        else:
            return "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci"

    def get_rowstore_table_options(self) -> str:
        """Get options for OLTP/transactional tables"""
        if self.db_type == DatabaseType.SINGLESTORE:
            return "ROWSTORE"  # Better for OLTP workloads
        else:
            return "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci"

    def get_columnstore_table_options(self) -> str:
        """Get options for analytical/time-series tables"""
        if self.db_type == DatabaseType.SINGLESTORE:
            return "COLUMNSTORE"  # Better for analytical queries
        else:
            return "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci"

    def supports_foreign_keys(self) -> bool:
        """Check if database supports foreign keys"""
        # SingleStore has limited foreign key support
        return self.db_type == DatabaseType.MYSQL

    def get_shard_key(self, table_name: str) -> str:
        """Get optimal shard key for SingleStore tables"""
        if self.db_type != DatabaseType.SINGLESTORE:
            return ""

        # Optimal shard keys for different table types
        shard_keys = {
            'orders': 'SHARD KEY(user_id)',
            'order_items': 'SHARD KEY(order_id)',
            'customers': 'SHARD KEY(c_w_id, c_d_id)',
            'stock': 'SHARD KEY(s_w_id)',
            'history': 'SHARD KEY(h_w_id)',
            'sensor_data': 'SHARD KEY(sd_device_id)',
            'device_events': 'SHARD KEY(de_device_id)',
            'staging_customer': 'SHARD KEY(sc_batch_id)',
            'staging_trade': 'SHARD KEY(st_batch_id)',
        }
        return shard_keys.get(table_name, '')

    def get_sort_key(self, table_name: str) -> str:
        """Get optimal sort key for SingleStore columnstore tables"""
        if self.db_type != DatabaseType.SINGLESTORE:
            return ""

        # Optimal sort keys for columnstore tables
        sort_keys = {
            'sensor_data': 'KEY(sd_timestamp, sd_device_id) USING CLUSTERED COLUMNSTORE',
            'aggregated_metrics': 'KEY(am_timestamp, am_device_id) USING CLUSTERED COLUMNSTORE',
            'device_events': 'KEY(de_timestamp, de_device_id) USING CLUSTERED COLUMNSTORE',
            'history': 'KEY(h_date) USING CLUSTERED COLUMNSTORE',
        }
        return sort_keys.get(table_name, '')

    def optimize_index_creation(self, index_sql: str) -> str:
        """Optimize index creation based on database type"""
        if self.db_type == DatabaseType.SINGLESTORE:
            # SingleStore automatically creates indexes on shard keys
            # Skip redundant indexes
            if 'FOREIGN KEY' in index_sql:
                return ''  # SingleStore has limited FK support
            if 'idx_' in index_sql.lower() and any(skip in index_sql.lower() for skip in
                ['shard', 'primary', 'unique']):
                return ''  # Skip redundant indexes
        return index_sql

    def get_bulk_insert_optimization(self) -> Dict[str, Any]:
        """Get bulk insert optimization settings"""
        if self.db_type == DatabaseType.SINGLESTORE:
            return {
                'batch_size': 10000,  # Larger batches for SingleStore
                'use_load_data': True,
                'disable_indexes': False,  # SingleStore handles this automatically
                'multi_statement': True,
            }
        else:
            return {
                'batch_size': 1000,
                'use_load_data': False,
                'disable_indexes': True,
                'multi_statement': False,
            }

    def format_timestamp_query(self, column: str, interval: str) -> str:
        """Format timestamp queries for compatibility"""
        if self.db_type == DatabaseType.SINGLESTORE:
            # SingleStore syntax
            return f"{column} >= NOW() - INTERVAL {interval}"
        else:
            # MySQL syntax
            return f"{column} >= DATE_SUB(NOW(), INTERVAL {interval})"

    def get_random_row_query(self, table: str, id_column: str) -> str:
        """Get query for selecting random row (optimized per database)"""
        if self.db_type == DatabaseType.SINGLESTORE:
            # SingleStore optimized random selection
            return f"SELECT {id_column} FROM {table} ORDER BY RAND() LIMIT 1"
        else:
            # MySQL optimized random selection
            return f"SELECT {id_column} FROM {table} ORDER BY RAND() LIMIT 1"

    def supports_parallel_execution(self) -> bool:
        """Check if database supports parallel query execution"""
        return self.db_type == DatabaseType.SINGLESTORE

    def get_query_timeout_setting(self) -> Optional[str]:
        """Get query timeout setting for the database"""
        if self.db_type == DatabaseType.SINGLESTORE:
            return "SET SESSION max_execution_time = 300000"  # 5 minutes
        else:
            return "SET SESSION max_execution_time = 300000"  # MySQL 5.7.8+

    def measure_query(self, conn, query: str, params=None, commit=False) -> Tuple[float, Any]:
        """Execute and measure query performance"""
        cursor = conn.cursor()
        start = time.time()

        try:
            # Enable profiling for SingleStore if needed
            if self.db_type == DatabaseType.SINGLESTORE:
                cursor.execute("SET profiling = 1", multi=True)

            cursor.execute(query, params)

            if commit:
                conn.commit()

            results = cursor.fetchall() if cursor.with_rows else None
            elapsed = (time.time() - start) * 1000  # Convert to ms

            # Get query profile if available (SingleStore)
            if self.db_type == DatabaseType.SINGLESTORE:
                try:
                    cursor.execute("SHOW PROFILE", multi=True)
                    profile = cursor.fetchall()
                    # Log profile for analysis if needed
                except:
                    pass

            return elapsed, results

        except Exception as e:
            conn.rollback()
            print(f"Query error ({self.db_type.value}): {e}")
            return -1, None
        finally:
            cursor.close()

    @staticmethod
    def detect_database_type(conn) -> DatabaseType:
        """Detect if connection is to MySQL or SingleStore"""
        cursor = conn.cursor()
        try:
            cursor.execute("SELECT @@version_comment")
            result = cursor.fetchone()
            if result and 'singlestore' in result[0].lower():
                return DatabaseType.SINGLESTORE
            elif result and 'memsql' in result[0].lower():  # Legacy name
                return DatabaseType.SINGLESTORE
            else:
                return DatabaseType.MYSQL
        except:
            return DatabaseType.MYSQL
        finally:
            cursor.close()