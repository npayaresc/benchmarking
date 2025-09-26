"""
Optimized SingleStore Cloud Connector with Connection Pooling
"""
import os
import singlestoredb
from contextlib import contextmanager
from queue import Queue, Empty
import threading
import time

class OptimizedSingleStoreConnector:
    """High-performance SingleStore connector with connection pooling"""

    def __init__(self, environment='cloud', pool_size=10):
        self.environment = environment
        self.pool_size = pool_size
        self.config = self._get_config(environment)
        self.pool = None
        self.lock = threading.Lock()
        self._initialize_pool()

    def _get_config(self, env):
        """Get configuration for specified environment"""
        if env == 'cloud':
            return {
                'host': os.getenv('CLOUD_SINGLESTORE_HOST'),
                'port': int(os.getenv('CLOUD_SINGLESTORE_PORT', 3306)),
                'user': os.getenv('CLOUD_SINGLESTORE_USER'),
                'password': os.getenv('CLOUD_SINGLESTORE_PASSWORD'),
                'database': os.getenv('CLOUD_SINGLESTORE_DATABASE')
            }
        else:  # local
            return {
                'host': os.getenv('LOCAL_SINGLESTORE_HOST', 'localhost'),
                'port': int(os.getenv('LOCAL_SINGLESTORE_PORT', 3306)),
                'user': os.getenv('LOCAL_SINGLESTORE_USER', 'root'),
                'password': os.getenv('LOCAL_SINGLESTORE_PASSWORD', 'root'),
                'database': os.getenv('LOCAL_SINGLESTORE_DATABASE', 'benchmark_db')
            }

    def _initialize_pool(self):
        """Initialize connection pool"""
        self.pool = Queue(maxsize=self.pool_size)

        print(f"🔄 Creating optimized connection pool ({self.pool_size} connections)...")

        # Pre-create all connections
        for i in range(self.pool_size):
            try:
                conn = self._create_optimized_connection()
                self.pool.put(conn)
                print(f"   Connection {i+1}/{self.pool_size} ready")
            except Exception as e:
                print(f"   ❌ Failed to create connection {i+1}: {e}")
                break

        print(f"✅ Connection pool initialized with {self.pool.qsize()} connections")

    def _create_optimized_connection(self):
        """Create optimized SingleStore connection"""
        return singlestoredb.connect(
            host=self.config['host'],
            port=self.config['port'],
            user=self.config['user'],
            password=self.config['password'],
            database=self.config['database'],
            autocommit=False,  # Manual commit for batching
            local_infile=True,  # Enable bulk loading
            connect_timeout=30,
            read_timeout=300,
            write_timeout=300,
            charset='utf8mb4',
            # Connection pool optimization
            pool_reset_connection=False,
            pool_name='singlestore_benchmark'
        )

    @contextmanager
    def get_connection(self):
        """Get connection from pool with automatic return"""
        conn = None
        try:
            # Try to get connection from pool
            try:
                conn = self.pool.get(block=True, timeout=10)
            except Empty:
                # Pool exhausted, create new temporary connection
                print("⚠ Pool exhausted, creating temporary connection")
                conn = self._create_optimized_connection()

            # Verify connection is still alive
            try:
                conn.ping()
            except:
                # Connection dead, create new one
                try:
                    conn.close()
                except:
                    pass
                conn = self._create_optimized_connection()

            yield conn

        finally:
            # Return connection to pool
            if conn:
                try:
                    # Reset connection state
                    conn.rollback()
                    # Try to return to pool
                    try:
                        self.pool.put(conn, block=False)
                    except:
                        # Pool full, close connection
                        conn.close()
                except Exception as e:
                    # Connection error, close it
                    try:
                        conn.close()
                    except:
                        pass

    def get_simple_connection(self):
        """Get simple connection (legacy compatibility)"""
        return self._create_optimized_connection()

    def test_connection(self):
        """Test connection to database"""
        try:
            with self.get_connection() as conn:
                cursor = conn.cursor()
                cursor.execute("SELECT 1")
                result = cursor.fetchone()
                cursor.close()
                return result[0] == 1
        except Exception as e:
            print(f"Connection test failed: {e}")
            return False

    def close_pool(self):
        """Close all connections in pool"""
        print("🔄 Closing connection pool...")
        closed = 0
        while not self.pool.empty():
            try:
                conn = self.pool.get(block=False)
                conn.close()
                closed += 1
            except Empty:
                break
            except Exception as e:
                print(f"Error closing connection: {e}")
        print(f"✅ Closed {closed} connections")

# For compatibility with existing code
class SingleStoreConnector(OptimizedSingleStoreConnector):
    """Alias for backward compatibility"""
    pass