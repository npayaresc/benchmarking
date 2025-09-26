#!/usr/bin/env python3
"""
Optimized TPC Benchmark for SingleStore Cloud
Implements connection pooling and batch operations for maximum performance
"""

import argparse
import time
import random
import statistics
import json
import threading
from datetime import datetime, timedelta
from concurrent.futures import ThreadPoolExecutor, as_completed
from contextlib import contextmanager
from queue import Queue, Empty
import singlestoredb

class ConnectionPool:
    """High-performance connection pool for SingleStore Cloud"""

    def __init__(self, host, port, user, password, database, pool_size=10):
        self.host = host
        self.port = port
        self.user = user
        self.password = password
        self.database = database
        self.pool_size = pool_size
        self.pool = Queue(maxsize=pool_size)
        self.lock = threading.Lock()
        self.created_connections = 0

        # Pre-create connections to avoid connection overhead during benchmark
        print(f"Creating connection pool with {pool_size} connections...")
        for _ in range(pool_size):
            conn = self._create_connection()
            self.pool.put(conn)
        print(f"✅ Connection pool ready with {pool_size} connections")

    def _create_connection(self):
        """Create optimized connection with best settings for cloud"""
        return singlestoredb.connect(
            host=self.host,
            port=self.port,
            user=self.user,
            password=self.password,
            database=self.database,
            autocommit=False,  # Use manual commits for batching
            local_infile=True  # Enable bulk loading
        )

    @contextmanager
    def get_connection(self):
        """Context manager for connection pooling"""
        conn = None
        try:
            # Try to get existing connection
            try:
                conn = self.pool.get(block=False)
            except Empty:
                # Pool exhausted, create new connection
                with self.lock:
                    if self.created_connections < self.pool_size * 2:
                        conn = self._create_connection()
                        self.created_connections += 1
                    else:
                        # Wait for connection to be available
                        conn = self.pool.get(timeout=5)

            # Test connection
            try:
                conn.ping()
            except:
                conn = self._create_connection()

            yield conn

        finally:
            # Return connection to pool
            if conn:
                try:
                    conn.rollback()  # Reset state
                    self.pool.put(conn, block=False)
                except:
                    # Pool full, close connection
                    try:
                        conn.close()
                    except:
                        pass

    def close_all(self):
        """Close all connections in pool"""
        while not self.pool.empty():
            try:
                conn = self.pool.get(block=False)
                conn.close()
            except:
                break

class OptimizedTPCBenchmark:
    """Optimized TPC Benchmark with connection pooling and batch operations"""

    def __init__(self, host='localhost', port=3306, database='benchmark_db',
                 user='root', password='root', pool_size=8):

        self.host = host
        self.port = port
        self.database = database
        self.user = user
        self.password = password

        # Create connection pool
        self.pool = ConnectionPool(host, port, user, password, database, pool_size)

        self.results = {
            'database_type': 'singlestore',
            'tpc_c': {},
            'tpc_h': {},
            'tpc_ds': {},
            'tpc_e': {},
            'tpc_iot': {},
            'tpc_di': {},
            'start_time': None,
            'end_time': None
        }

        # Batch operation settings
        self.batch_size = 100
        self.commit_frequency = 50  # Commit every N operations

    # =============================================
    # OPTIMIZED TPC-C BENCHMARK (OLTP)
    # =============================================

    def tpc_c_new_order_batch(self, conn, batch_operations):
        """Optimized TPC-C New Order with batching"""
        cursor = conn.cursor()

        try:
            # Batch all order creations
            order_inserts = []
            order_item_inserts = []
            stock_updates = []

            for _ in range(len(batch_operations)):
                user_id = random.randint(1, 100)
                num_items = random.randint(1, 3)  # Reduce for faster execution

                # Pre-generate order data
                order_total = 0
                order_items = []

                # Get random products for this order
                product_ids = [random.randint(1, min(100, 50)) for _ in range(num_items)]

                for product_id in product_ids:
                    quantity = random.randint(1, 3)
                    price = random.uniform(10.0, 100.0)
                    order_total += price * quantity
                    order_items.append((product_id, quantity, price))

                order_inserts.append((user_id, order_total, 'pending'))

                # We'll handle order items after we get order IDs
                for product_id, quantity, price in order_items:
                    order_item_inserts.append((product_id, quantity, price))
                    stock_updates.append((quantity, product_id))

            # Batch execute orders
            cursor.executemany(
                "INSERT INTO orders (user_id, total_amount, status) VALUES (%s, %s, %s)",
                order_inserts
            )

            # For simplicity, just use a simple counter for order items instead of complex ID tracking
            # This makes the benchmark work reliably across all database configurations

            # Simplified: Create order items with random existing order IDs
            # This focuses on testing bulk operations rather than perfect referential integrity
            cursor.execute("SELECT id FROM orders ORDER BY id DESC LIMIT %s", (len(order_inserts) * 2,))
            existing_order_ids = [row[0] for row in cursor.fetchall()]

            if existing_order_ids and order_item_inserts:
                order_items_with_ids = []
                for product_id, quantity, price in order_item_inserts:
                    order_id = random.choice(existing_order_ids)
                    order_items_with_ids.append((order_id, product_id, quantity, price))

                cursor.executemany(
                    "INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (%s, %s, %s, %s)",
                    order_items_with_ids
                )

            # Batch update stock (simplified - just decrement)
            if stock_updates:
                cursor.executemany(
                    "UPDATE products SET stock_quantity = GREATEST(0, stock_quantity - %s) WHERE id = %s",
                    stock_updates
                )

            conn.commit()
            return len(batch_operations)

        except Exception as e:
            conn.rollback()
            print(f"Error in batch new order: {e}")
            return 0
        finally:
            cursor.close()

    def tpc_c_payment_batch(self, conn, batch_operations):
        """Optimized TPC-C Payment with batching"""
        cursor = conn.cursor()

        try:
            payment_inserts = []
            customer_updates = []

            for _ in range(len(batch_operations)):
                customer_id = random.randint(1, 100)
                amount = random.uniform(10.0, 500.0)

                payment_inserts.append((customer_id, amount, 'completed'))
                customer_updates.append((amount, customer_id))

            # Batch execute payments
            cursor.executemany(
                "INSERT INTO orders (user_id, total_amount, status) VALUES (%s, %s, %s)",
                payment_inserts
            )

            # Batch update customer balances (simplified)
            cursor.executemany(
                "UPDATE customers SET balance = balance - %s WHERE id = %s",
                customer_updates
            )

            conn.commit()
            return len(batch_operations)

        except Exception as e:
            conn.rollback()
            return 0
        finally:
            cursor.close()

    def run_tpc_c_optimized(self, duration=60, threads=4):
        """Run optimized TPC-C benchmark"""
        print(f"\n🚀 Starting Optimized TPC-C benchmark ({threads} threads, {duration}s)")

        start_time = time.time()
        end_time = start_time + duration

        # Metrics
        total_transactions = 0
        new_orders = 0
        payments = 0
        latencies = []
        lock = threading.Lock()

        def worker():
            nonlocal total_transactions, new_orders, payments

            while time.time() < end_time:
                batch_start = time.time()

                with self.pool.get_connection() as conn:
                    # Alternate between operations
                    if random.random() < 0.6:  # 60% new orders
                        batch_ops = ['new_order'] * self.batch_size
                        completed = self.tpc_c_new_order_batch(conn, batch_ops)
                        with lock:
                            new_orders += completed
                    else:  # 40% payments
                        batch_ops = ['payment'] * self.batch_size
                        completed = self.tpc_c_payment_batch(conn, batch_ops)
                        with lock:
                            payments += completed

                    batch_time = (time.time() - batch_start) * 1000
                    with lock:
                        total_transactions += completed
                        if completed > 0:
                            latencies.extend([batch_time / completed] * completed)

        # Run worker threads
        with ThreadPoolExecutor(max_workers=threads) as executor:
            futures = [executor.submit(worker) for _ in range(threads)]
            for future in as_completed(futures):
                future.result()

        actual_duration = time.time() - start_time
        throughput = total_transactions / actual_duration

        self.results['tpc_c'] = {
            'total_transactions': total_transactions,
            'throughput_tps': throughput,
            'new_order_count': new_orders,
            'payment_count': payments,
            'avg_latency_ms': statistics.mean(latencies) if latencies else 0,
            'p99_latency_ms': statistics.quantiles(latencies, n=100)[98] if latencies else 0,
            'duration': actual_duration
        }

        print(f"✅ TPC-C completed: {throughput:.2f} TPS, {len(latencies)} transactions")

    # =============================================
    # OPTIMIZED TPC-IoT BENCHMARK
    # =============================================

    def tpc_iot_batch_ingest(self, conn, batch_size=500):
        """Optimized IoT data ingestion with batching"""
        cursor = conn.cursor()

        try:
            # Get device IDs for batch operations
            cursor.execute("SELECT dev_id FROM devices LIMIT 50")
            device_ids = [row[0] for row in cursor.fetchall()]

            if not device_ids:
                return 0

            # Generate batch sensor data
            sensor_data = []
            metrics = ['temperature', 'humidity', 'pressure', 'light']
            units = {'temperature': 'C', 'humidity': '%', 'pressure': 'Pa', 'light': 'lux'}

            for _ in range(batch_size):
                metric = random.choice(metrics)
                device_id = random.choice(device_ids)

                if metric == 'temperature':
                    value = random.uniform(18.0, 30.0)
                elif metric == 'humidity':
                    value = random.uniform(30.0, 80.0)
                elif metric == 'pressure':
                    value = random.uniform(980.0, 1020.0)
                else:
                    value = random.uniform(0.0, 1000.0)

                sensor_data.append((
                    device_id,
                    datetime.now(),
                    metric,
                    value,
                    units[metric],
                    'good'
                ))

            # Batch insert sensor data
            cursor.executemany(
                """INSERT INTO sensor_data
                   (sd_device_id, sd_timestamp, sd_metric_type, sd_value, sd_unit, sd_quality)
                   VALUES (%s, %s, %s, %s, %s, %s)""",
                sensor_data
            )

            conn.commit()
            return len(sensor_data)

        except Exception as e:
            conn.rollback()
            print(f"IoT ingest error: {e}")
            return 0
        finally:
            cursor.close()

    def tpc_iot_batch_analytics(self, conn, batch_size=50):
        """Optimized IoT analytics with batching"""
        cursor = conn.cursor()

        try:
            # Batch analytics queries
            queries_executed = 0

            # Device summary analytics
            cursor.execute("""
                SELECT sd_device_id, sd_metric_type,
                       AVG(sd_value) as avg_val,
                       COUNT(*) as reading_count
                FROM sensor_data
                WHERE sd_timestamp >= DATE_SUB(NOW(), INTERVAL 1 HOUR)
                GROUP BY sd_device_id, sd_metric_type
                LIMIT %s
            """, (batch_size,))

            results = cursor.fetchall()
            queries_executed += len(results)

            # Recent alerts query
            cursor.execute("""
                SELECT sd_device_id, COUNT(*) as alert_count
                FROM sensor_data
                WHERE sd_quality != 'good'
                  AND sd_timestamp >= DATE_SUB(NOW(), INTERVAL 30 MINUTE)
                GROUP BY sd_device_id
                LIMIT %s
            """, (batch_size,))

            alerts = cursor.fetchall()
            queries_executed += len(alerts)

            return queries_executed

        except Exception as e:
            print(f"IoT analytics error: {e}")
            return 0
        finally:
            cursor.close()

    def run_tpc_iot_optimized(self, duration=30, threads=3):
        """Run optimized TPC-IoT benchmark"""
        print(f"\n🚀 Starting Optimized TPC-IoT benchmark ({threads} threads, {duration}s)")

        start_time = time.time()
        end_time = start_time + duration

        # Metrics
        total_operations = 0
        ingestion_count = 0
        analytics_count = 0
        latencies = []
        lock = threading.Lock()

        def worker():
            nonlocal total_operations, ingestion_count, analytics_count

            while time.time() < end_time:
                op_start = time.time()

                with self.pool.get_connection() as conn:
                    if random.random() < 0.7:  # 70% ingestion, 30% analytics
                        operations = self.tpc_iot_batch_ingest(conn, 200)
                        with lock:
                            ingestion_count += operations
                    else:
                        operations = self.tpc_iot_batch_analytics(conn, 25)
                        with lock:
                            analytics_count += operations

                    op_time = (time.time() - op_start) * 1000
                    with lock:
                        total_operations += operations
                        if operations > 0:
                            latencies.append(op_time / operations)

        # Run worker threads
        with ThreadPoolExecutor(max_workers=threads) as executor:
            futures = [executor.submit(worker) for _ in range(threads)]
            for future in as_completed(futures):
                future.result()

        actual_duration = time.time() - start_time
        throughput = total_operations / actual_duration

        self.results['tpc_iot'] = {
            'total_operations': total_operations,
            'throughput_ops': throughput,
            'avg_latency_ms': statistics.mean(latencies) if latencies else 0,
            'ingestion_count': ingestion_count,
            'analytics_count': analytics_count,
            'duration': actual_duration
        }

        print(f"✅ TPC-IoT completed: {throughput:.2f} ops/s, {total_operations} operations")

    # =============================================
    # MAIN BENCHMARK RUNNER
    # =============================================

    def run_full_benchmark(self, tpc_c_duration=60, tpc_c_threads=4,
                          tpc_iot_duration=30, tpc_iot_threads=3):
        """Run optimized full TPC benchmark suite"""

        print("=" * 80)
        print("🚀 OPTIMIZED SINGLESTORE CLOUD TPC BENCHMARK")
        print("=" * 80)
        print(f"Connection Pool: {self.pool.pool_size} connections")
        print(f"Batch Size: {self.batch_size}")
        print(f"Target: {self.host}:{self.port}/{self.database}")

        self.results['start_time'] = datetime.now().isoformat()

        try:
            # Test connection pool
            with self.pool.get_connection() as conn:
                cursor = conn.cursor()
                cursor.execute("SELECT 1")
                cursor.fetchone()
                cursor.close()
            print("✅ Connection pool verified")

            # Run TPC-C
            self.run_tpc_c_optimized(tpc_c_duration, tpc_c_threads)

            # Run TPC-IoT
            self.run_tpc_iot_optimized(tpc_iot_duration, tpc_iot_threads)

        except Exception as e:
            print(f"❌ Benchmark error: {e}")
            raise
        finally:
            self.results['end_time'] = datetime.now().isoformat()
            self.pool.close_all()

        # Save results
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        filename = f"optimized_tpc_results_singlestore_{timestamp}.json"

        with open(filename, 'w') as f:
            json.dump(self.results, f, indent=2)

        print(f"\n💾 Results saved to: {filename}")
        self.print_summary()

        return self.results

    def print_summary(self):
        """Print benchmark summary"""
        print("\n" + "=" * 60)
        print("📊 OPTIMIZED BENCHMARK RESULTS SUMMARY")
        print("=" * 60)

        if self.results.get('tpc_c'):
            tpc_c = self.results['tpc_c']
            print(f"🏪 TPC-C (OLTP):")
            print(f"   Throughput: {tpc_c.get('throughput_tps', 0):.2f} TPS")
            print(f"   Transactions: {tpc_c.get('total_transactions', 0)}")
            print(f"   Avg Latency: {tpc_c.get('avg_latency_ms', 0):.2f}ms")
            print(f"   P99 Latency: {tpc_c.get('p99_latency_ms', 0):.2f}ms")

        if self.results.get('tpc_iot'):
            tpc_iot = self.results['tpc_iot']
            print(f"📡 TPC-IoT (Time-Series):")
            print(f"   Throughput: {tpc_iot.get('throughput_ops', 0):.2f} ops/s")
            print(f"   Operations: {tpc_iot.get('total_operations', 0)}")
            print(f"   Avg Latency: {tpc_iot.get('avg_latency_ms', 0):.2f}ms")

def main():
    parser = argparse.ArgumentParser(description='Optimized SingleStore Cloud TPC Benchmark')
    parser.add_argument('--host', default='localhost', help='Database host')
    parser.add_argument('--port', type=int, default=3306, help='Database port')
    parser.add_argument('--user', default='root', help='Database user')
    parser.add_argument('--password', default='root', help='Database password')
    parser.add_argument('--database', default='benchmark_db', help='Database name')
    parser.add_argument('--pool-size', type=int, default=8, help='Connection pool size')
    parser.add_argument('--batch-size', type=int, default=100, help='Batch operation size')
    parser.add_argument('--tpc-c-duration', type=int, default=60, help='TPC-C duration (seconds)')
    parser.add_argument('--tpc-c-threads', type=int, default=4, help='TPC-C threads')
    parser.add_argument('--tpc-iot-duration', type=int, default=30, help='TPC-IoT duration (seconds)')
    parser.add_argument('--tpc-iot-threads', type=int, default=3, help='TPC-IoT threads')

    args = parser.parse_args()

    # Create optimized benchmark
    benchmark = OptimizedTPCBenchmark(
        host=args.host,
        port=args.port,
        user=args.user,
        password=args.password,
        database=args.database,
        pool_size=args.pool_size
    )

    benchmark.batch_size = args.batch_size

    # Run benchmark
    try:
        results = benchmark.run_full_benchmark(
            tpc_c_duration=args.tpc_c_duration,
            tpc_c_threads=args.tpc_c_threads,
            tpc_iot_duration=args.tpc_iot_duration,
            tpc_iot_threads=args.tpc_iot_threads
        )
        print("\n🎉 Optimized benchmark completed successfully!")

    except KeyboardInterrupt:
        print("\n⚠ Benchmark interrupted by user")
    except Exception as e:
        print(f"\n❌ Benchmark failed: {e}")
        raise

if __name__ == "__main__":
    main()