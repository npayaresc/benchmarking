#!/usr/bin/env python3
"""
Unified TPC Benchmark Suite for MySQL and SingleStore
Automatically detects database type and optimizes accordingly
"""

import argparse
import time
import random
import statistics
import json
from datetime import datetime, timedelta
from concurrent.futures import ThreadPoolExecutor, as_completed
import mysql.connector

from database_adapter import DatabaseAdapter, DatabaseType

class UnifiedTPCBenchmark:
    def __init__(self, db_type=None, host='localhost', port=3306, database='benchmark_db',
                 user='root', password='root'):

        # Auto-detect database type if not specified
        if db_type is None:
            temp_conn = mysql.connector.connect(
                host=host, port=port, user=user, password=password, database=database
            )
            self.db_type = DatabaseAdapter.detect_database_type(temp_conn)
            temp_conn.close()
            print(f"Auto-detected database: {self.db_type.value.upper()}")
        else:
            self.db_type = DatabaseType(db_type)
            print(f"Using specified database: {self.db_type.value.upper()}")

        # Initialize adapter with detected/specified type
        self.adapter = DatabaseAdapter(
            self.db_type, host=host, port=port,
            database=database, user=user, password=password
        )

        self.results = {
            'database_type': self.db_type.value,
            'tpc_c': {},
            'tpc_h': {},
            'tpc_ds': {},
            'tpc_e': {},
            'tpc_iot': {},
            'tpc_di': {},
            'start_time': None,
            'end_time': None
        }

    def get_connection(self):
        """Get optimized database connection"""
        return self.adapter.get_connection()

    # =============================================
    # TPC-C BENCHMARK (OLTP)
    # =============================================

    def tpc_c_new_order(self, conn):
        """TPC-C New Order transaction optimized for database type"""
        user_id = random.randint(1, 100)
        num_items = random.randint(1, 5)

        start = time.time()
        cursor = conn.cursor()

        try:
            # Create order
            cursor.execute(
                "INSERT INTO orders (user_id, total_amount, status) VALUES (%s, %s, %s)",
                (user_id, 0, 'pending')
            )
            order_id = cursor.lastrowid

            total = 0

            # Batch product lookups for SingleStore
            if self.db_type == DatabaseType.SINGLESTORE:
                product_ids = [random.randint(1, 100) for _ in range(num_items)]
                placeholders = ','.join(['%s'] * len(product_ids))
                cursor.execute(
                    f"SELECT id, price, stock_quantity FROM products WHERE id IN ({placeholders}) FOR UPDATE",
                    product_ids
                )
                products = {row[0]: (row[1], row[2]) for row in cursor.fetchall()}

                # Batch updates and inserts
                order_items = []
                stock_updates = []

                for product_id in product_ids:
                    if product_id in products:
                        price, stock = products[product_id]
                        quantity = random.randint(1, min(5, stock))
                        if stock >= quantity:
                            order_items.append((order_id, product_id, quantity, price))
                            stock_updates.append((quantity, product_id))
                            total += price * quantity

                # Batch insert order items
                if order_items:
                    cursor.executemany(
                        "INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (%s, %s, %s, %s)",
                        order_items
                    )

                # Batch update stock
                if stock_updates:
                    cursor.executemany(
                        "UPDATE products SET stock_quantity = stock_quantity - %s WHERE id = %s",
                        stock_updates
                    )
            else:
                # Original MySQL logic
                for _ in range(num_items):
                    product_id = random.randint(1, 100)
                    quantity = random.randint(1, 5)

                    cursor.execute(
                        "SELECT price, stock_quantity FROM products WHERE id = %s FOR UPDATE",
                        (product_id,)
                    )
                    result = cursor.fetchone()
                    if result:
                        price, stock = result
                        if stock >= quantity:
                            cursor.execute(
                                "UPDATE products SET stock_quantity = stock_quantity - %s WHERE id = %s",
                                (quantity, product_id)
                            )
                            cursor.execute(
                                "INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (%s, %s, %s, %s)",
                                (order_id, product_id, quantity, price)
                            )
                            total += price * quantity

            # Update order total
            cursor.execute("UPDATE orders SET total_amount = %s WHERE id = %s", (total, order_id))
            conn.commit()

        except Exception as e:
            conn.rollback()
            print(f"TPC-C New Order error: {e}")
            return -1
        finally:
            cursor.close()

        return (time.time() - start) * 1000

    def run_tpc_c_benchmark(self, duration_seconds=60, threads=4):
        """Run TPC-C benchmark with database-specific optimizations"""
        print(f"\n{'='*60}")
        print(f"Starting TPC-C benchmark on {self.db_type.value.upper()}")
        print(f"Duration: {duration_seconds}s, Threads: {threads}")
        print(f"{'='*60}")

        results = {'new_order': [], 'payment': []}

        # Adjust thread count for SingleStore (can handle more)
        if self.db_type == DatabaseType.SINGLESTORE:
            threads = min(threads * 2, 16)  # Double threads for SingleStore
            print(f"Adjusted threads for SingleStore: {threads}")

        def worker():
            conn = self.get_connection()
            end_time = time.time() + duration_seconds

            while time.time() < end_time:
                if random.random() < 0.6:
                    elapsed = self.tpc_c_new_order(conn)
                    if elapsed > 0:
                        results['new_order'].append(elapsed)
                else:
                    # Payment transaction (simplified)
                    start = time.time()
                    cursor = conn.cursor()
                    try:
                        user_id = random.randint(1, 100)
                        cursor.execute(
                            "UPDATE users SET updated_at = NOW() WHERE id = %s",
                            (user_id,)
                        )
                        conn.commit()
                        elapsed = (time.time() - start) * 1000
                        results['payment'].append(elapsed)
                    except:
                        conn.rollback()
                    finally:
                        cursor.close()

                time.sleep(random.uniform(0.001, 0.01))  # Reduced think time

            conn.close()

        with ThreadPoolExecutor(max_workers=threads) as executor:
            futures = [executor.submit(worker) for _ in range(threads)]

            for i in range(duration_seconds):
                time.sleep(1)
                print(f"Progress: {i+1}/{duration_seconds}s", end='\r')

            for future in as_completed(futures):
                future.result()

        # Calculate statistics
        all_times = results['new_order'] + results['payment']
        if all_times:
            self.results['tpc_c'] = {
                'total_transactions': len(all_times),
                'throughput_tps': len(all_times) / duration_seconds,
                'new_order_count': len(results['new_order']),
                'payment_count': len(results['payment']),
                'avg_latency_ms': statistics.mean(all_times),
                'p99_latency_ms': sorted(all_times)[int(len(all_times) * 0.99)] if len(all_times) > 10 else max(all_times)
            }

        print(f"\nTPC-C Results: {len(all_times)} transactions, {len(all_times)/duration_seconds:.2f} TPS")

    # =============================================
    # TPC-IoT BENCHMARK (Time-series)
    # =============================================

    def tpc_iot_sensor_ingestion(self, conn):
        """IoT sensor data ingestion optimized for database type"""
        start = time.time()
        cursor = conn.cursor()

        try:
            # Get random device ID
            query = self.adapter.get_random_row_query('devices', 'dev_id')
            cursor.execute(query)
            result = cursor.fetchone()
            if not result:
                return -1
            device_id = result[0]

            metric_types = ['temperature', 'humidity', 'pressure', 'light', 'motion']

            if self.db_type == DatabaseType.SINGLESTORE:
                # Batch insert for SingleStore (much faster)
                sensor_data = []
                batch_size = 50  # Larger batch for SingleStore

                for _ in range(batch_size):
                    metric_type = random.choice(metric_types)
                    unit = {'temperature': 'C', 'humidity': '%', 'pressure': 'Pa',
                           'light': 'lux', 'motion': 'bool'}[metric_type]
                    value = random.uniform(0, 100)

                    sensor_data.append((
                        device_id, datetime.now(), metric_type, value, unit,
                        random.choice(['good', 'poor'])
                    ))

                cursor.executemany("""
                    INSERT INTO sensor_data (sd_device_id, sd_timestamp, sd_metric_type,
                                           sd_value, sd_unit, sd_quality)
                    VALUES (%s, %s, %s, %s, %s, %s)
                """, sensor_data)
            else:
                # Smaller batch for MySQL
                sensor_data = []
                for _ in range(10):
                    metric_type = random.choice(metric_types)
                    unit = {'temperature': 'C', 'humidity': '%', 'pressure': 'Pa',
                           'light': 'lux', 'motion': 'bool'}[metric_type]
                    sensor_data.append((
                        device_id, datetime.now(), metric_type,
                        random.uniform(0, 100), unit, random.choice(['good', 'poor'])
                    ))

                cursor.executemany("""
                    INSERT INTO sensor_data (sd_device_id, sd_timestamp, sd_metric_type,
                                           sd_value, sd_unit, sd_quality)
                    VALUES (%s, %s, %s, %s, %s, %s)
                """, sensor_data)

            conn.commit()

        except Exception as e:
            conn.rollback()
            print(f"IoT ingestion error: {e}")
            return -1
        finally:
            cursor.close()

        return (time.time() - start) * 1000

    def tpc_iot_analytics(self, conn):
        """IoT analytics query optimized for database type"""
        start = time.time()
        cursor = conn.cursor()

        try:
            # Use database-specific timestamp formatting
            interval = "1 HOUR"
            timestamp_condition = self.adapter.format_timestamp_query('sd_timestamp', interval)

            query = f"""
                SELECT
                    sd_device_id,
                    sd_metric_type,
                    COUNT(*) as reading_count,
                    AVG(sd_value) as avg_value,
                    MIN(sd_value) as min_value,
                    MAX(sd_value) as max_value
                FROM sensor_data
                WHERE {timestamp_condition}
                    AND sd_quality = 'good'
                GROUP BY sd_device_id, sd_metric_type
                ORDER BY reading_count DESC
                LIMIT 20
            """

            cursor.execute(query)
            cursor.fetchall()

        except Exception as e:
            print(f"IoT analytics error: {e}")
            return -1
        finally:
            cursor.close()

        return (time.time() - start) * 1000

    def run_tpc_iot_benchmark(self, duration_seconds=60):
        """Run IoT benchmark with database-specific optimizations"""
        print(f"\n{'='*60}")
        print(f"Starting TPC-IoT benchmark on {self.db_type.value.upper()}")
        print(f"Duration: {duration_seconds}s")
        print(f"{'='*60}")

        conn = self.get_connection()
        results = {'ingestion': [], 'analytics': [], 'monitoring': []}

        end_time = time.time() + duration_seconds
        operations = 0

        while time.time() < end_time:
            operation_type = random.choice(['ingestion', 'analytics'])

            if operation_type == 'ingestion':
                elapsed = self.tpc_iot_sensor_ingestion(conn)
                if elapsed > 0:
                    results['ingestion'].append(elapsed)
            else:
                elapsed = self.tpc_iot_analytics(conn)
                if elapsed > 0:
                    results['analytics'].append(elapsed)

            operations += 1

            # Adjust sleep based on database type
            if self.db_type == DatabaseType.SINGLESTORE:
                time.sleep(0.05)  # Faster pace for SingleStore
            else:
                time.sleep(0.1)

        conn.close()

        # Calculate statistics
        all_times = results['ingestion'] + results['analytics']
        if all_times:
            self.results['tpc_iot'] = {
                'total_operations': operations,
                'throughput_ops': operations / duration_seconds,
                'avg_latency_ms': statistics.mean(all_times),
                'ingestion_count': len(results['ingestion']),
                'analytics_count': len(results['analytics'])
            }

        print(f"\nTPC-IoT Results: {operations} operations, {operations/duration_seconds:.2f} ops/sec")

    # =============================================
    # Benchmark Execution
    # =============================================

    def run_comprehensive_benchmark(self, **kwargs):
        """Run all TPC benchmarks with database-specific optimizations"""
        self.results['start_time'] = datetime.now()

        print("="*80)
        print(f"UNIFIED TPC BENCHMARK SUITE - {self.db_type.value.upper()}")
        print("="*80)

        # Run benchmarks based on parameters
        if kwargs.get('run_tpc_c', True):
            self.run_tpc_c_benchmark(
                duration_seconds=kwargs.get('tpc_c_duration', 30),
                threads=kwargs.get('tpc_c_threads', 4)
            )

        if kwargs.get('run_tpc_iot', True):
            self.run_tpc_iot_benchmark(
                duration_seconds=kwargs.get('tpc_iot_duration', 30)
            )

        # Add other benchmarks as needed...

        self.results['end_time'] = datetime.now()
        self.save_results()

    def save_results(self):
        """Save benchmark results with database type"""
        db_suffix = self.db_type.value
        filename = f"unified_tpc_results_{db_suffix}_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
        with open(filename, 'w') as f:
            json.dump(self.results, f, indent=2, default=str)
        print(f"\n{'='*80}")
        print(f"✅ RESULTS SAVED TO: {filename}")
        print(f"{'='*80}")


def main():
    parser = argparse.ArgumentParser(description='Unified TPC Benchmark for MySQL and SingleStore')
    parser.add_argument('--db-type', choices=['mysql', 'singlestore'],
                       help='Database type (auto-detect if not specified)')
    parser.add_argument('--host', default='localhost', help='Database host')
    parser.add_argument('--port', type=int, default=3306, help='Database port')
    parser.add_argument('--database', default='benchmark_db', help='Database name')
    parser.add_argument('--user', default='root', help='Database user')
    parser.add_argument('--password', default='root', help='Database password')

    # Benchmark parameters
    parser.add_argument('--tpc-c-duration', type=int, default=30, help='TPC-C duration in seconds')
    parser.add_argument('--tpc-c-threads', type=int, default=4, help='TPC-C threads')
    parser.add_argument('--tpc-iot-duration', type=int, default=30, help='TPC-IoT duration in seconds')

    parser.add_argument('--skip-tpc-c', action='store_true', help='Skip TPC-C')
    parser.add_argument('--skip-tpc-iot', action='store_true', help='Skip TPC-IoT')

    args = parser.parse_args()

    benchmark = UnifiedTPCBenchmark(
        db_type=args.db_type,
        host=args.host,
        port=args.port,
        database=args.database,
        user=args.user,
        password=args.password
    )

    benchmark.run_comprehensive_benchmark(
        run_tpc_c=not args.skip_tpc_c,
        tpc_c_duration=args.tpc_c_duration,
        tpc_c_threads=args.tpc_c_threads,
        run_tpc_iot=not args.skip_tpc_iot,
        tpc_iot_duration=args.tpc_iot_duration
    )


if __name__ == "__main__":
    main()