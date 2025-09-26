#!/usr/bin/env python3

import mysql.connector
import time
import random
import threading
import argparse
from datetime import datetime, timedelta
import json
import statistics

class TPCBenchmark:
    def __init__(self, host='localhost', port=3306, database='benchmark_db',
                 user='benchmark_user', password='benchmark_pass'):
        self.config = {
            'host': host,
            'port': port,
            'database': database,
            'user': user,
            'password': password,
            'autocommit': False,
            'pool_size': 10
        }
        self.results = {
            'tpc_c_like': [],
            'tpc_h_like': [],
            'start_time': None,
            'end_time': None
        }

    def get_connection(self):
        return mysql.connector.connect(**self.config)

    def measure_query(self, conn, query, params=None, commit=False):
        cursor = conn.cursor()
        start = time.time()
        try:
            cursor.execute(query, params)
            if commit:
                conn.commit()
            results = cursor.fetchall() if cursor.with_rows else None
            elapsed = (time.time() - start) * 1000  # ms
            return elapsed, results
        except Exception as e:
            conn.rollback()
            print(f"Error: {e}")
            return -1, None
        finally:
            cursor.close()

    def tpc_c_new_order(self, conn):
        """TPC-C like New Order transaction"""
        user_id = random.randint(1, 5)
        num_items = random.randint(1, 5)

        # Start transaction
        start = time.time()

        # Create order
        cursor = conn.cursor()
        cursor.execute(
            "INSERT INTO orders (user_id, total_amount, status) VALUES (%s, %s, %s)",
            (user_id, 0, 'pending')
        )
        order_id = cursor.lastrowid

        total = 0
        for _ in range(num_items):
            product_id = random.randint(1, 10)
            quantity = random.randint(1, 5)

            # Get product price and check stock
            cursor.execute("SELECT price, stock_quantity FROM products WHERE id = %s FOR UPDATE", (product_id,))
            price, stock = cursor.fetchone()

            if stock >= quantity:
                # Update stock
                cursor.execute(
                    "UPDATE products SET stock_quantity = stock_quantity - %s WHERE id = %s",
                    (quantity, product_id)
                )

                # Add order item
                cursor.execute(
                    "INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (%s, %s, %s, %s)",
                    (order_id, product_id, quantity, price)
                )

                total += price * quantity

        # Update order total
        cursor.execute("UPDATE orders SET total_amount = %s WHERE id = %s", (total, order_id))

        conn.commit()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def tpc_c_payment(self, conn):
        """TPC-C like Payment transaction"""
        user_id = random.randint(1, 5)
        amount = random.uniform(10, 500)

        start = time.time()
        cursor = conn.cursor()

        # Update user (simulate payment)
        cursor.execute(
            "UPDATE users SET updated_at = NOW() WHERE id = %s",
            (user_id,)
        )

        # Update order status
        cursor.execute(
            "UPDATE orders SET status = 'completed' WHERE user_id = %s AND status = 'pending' LIMIT 1",
            (user_id,)
        )

        conn.commit()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def tpc_h_query_1(self, conn):
        """TPC-H like Query 1: Summary Report"""
        query = """
        SELECT
            COUNT(*) as order_count,
            SUM(total_amount) as total_revenue,
            AVG(total_amount) as avg_order_value,
            MIN(total_amount) as min_order,
            MAX(total_amount) as max_order
        FROM orders
        WHERE order_date >= DATE_SUB(NOW(), INTERVAL 90 DAY)
        """
        elapsed, results = self.measure_query(conn, query)
        return elapsed

    def tpc_h_query_2(self, conn):
        """TPC-H like Query 2: Top Products"""
        query = """
        SELECT
            p.name,
            p.category,
            COUNT(oi.id) as times_ordered,
            SUM(oi.quantity) as total_quantity,
            SUM(oi.quantity * oi.price) as revenue
        FROM products p
        JOIN order_items oi ON p.id = oi.product_id
        GROUP BY p.id, p.name, p.category
        ORDER BY revenue DESC
        LIMIT 10
        """
        elapsed, results = self.measure_query(conn, query)
        return elapsed

    def tpc_h_query_3(self, conn):
        """TPC-H like Query 3: Customer Orders"""
        query = """
        SELECT
            u.username,
            COUNT(o.id) as order_count,
            SUM(o.total_amount) as total_spent,
            AVG(o.total_amount) as avg_order
        FROM users u
        LEFT JOIN orders o ON u.id = o.user_id
        GROUP BY u.id, u.username
        ORDER BY total_spent DESC
        """
        elapsed, results = self.measure_query(conn, query)
        return elapsed

    def tpc_h_query_4(self, conn):
        """TPC-H like Query 4: Order Priority"""
        query = """
        SELECT
            status,
            COUNT(*) as count,
            SUM(total_amount) as total,
            AVG(total_amount) as average
        FROM orders
        WHERE order_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)
        GROUP BY status
        ORDER BY count DESC
        """
        elapsed, results = self.measure_query(conn, query)
        return elapsed

    def run_tpc_c_benchmark(self, duration_seconds=60, threads=4):
        """Run TPC-C like OLTP benchmark"""
        print(f"\n{'='*60}")
        print(f"Starting TPC-C like benchmark")
        print(f"Duration: {duration_seconds}s, Threads: {threads}")
        print(f"{'='*60}")

        results = {
            'new_order': [],
            'payment': []
        }

        def worker():
            conn = self.get_connection()
            end_time = time.time() + duration_seconds

            while time.time() < end_time:
                # 60% new orders, 40% payments (typical TPC-C mix)
                if random.random() < 0.6:
                    elapsed = self.tpc_c_new_order(conn)
                    results['new_order'].append(elapsed)
                else:
                    elapsed = self.tpc_c_payment(conn)
                    results['payment'].append(elapsed)

                time.sleep(random.uniform(0.01, 0.05))  # Think time

            conn.close()

        threads_list = []
        start_time = time.time()

        for i in range(threads):
            t = threading.Thread(target=worker)
            t.start()
            threads_list.append(t)

        # Progress indicator
        for i in range(duration_seconds):
            time.sleep(1)
            print(f"Progress: {i+1}/{duration_seconds}s", end='\r')

        for t in threads_list:
            t.join()

        actual_duration = time.time() - start_time

        # Calculate statistics
        all_times = results['new_order'] + results['payment']

        print(f"\n\nTPC-C Like Results:")
        print(f"{'='*60}")
        print(f"Total Transactions: {len(all_times)}")
        print(f"Throughput: {len(all_times)/actual_duration:.2f} TPS")
        print(f"\nNew Order Transactions: {len(results['new_order'])}")
        if results['new_order']:
            print(f"  Avg Latency: {statistics.mean(results['new_order']):.2f} ms")
            print(f"  P50 Latency: {statistics.median(results['new_order']):.2f} ms")
            print(f"  P99 Latency: {sorted(results['new_order'])[int(len(results['new_order'])*0.99)]:.2f} ms")

        print(f"\nPayment Transactions: {len(results['payment'])}")
        if results['payment']:
            print(f"  Avg Latency: {statistics.mean(results['payment']):.2f} ms")
            print(f"  P50 Latency: {statistics.median(results['payment']):.2f} ms")
            print(f"  P99 Latency: {sorted(results['payment'])[int(len(results['payment'])*0.99)]:.2f} ms")

        self.results['tpc_c_like'] = {
            'duration': actual_duration,
            'total_transactions': len(all_times),
            'throughput_tps': len(all_times)/actual_duration,
            'new_order_count': len(results['new_order']),
            'payment_count': len(results['payment']),
            'avg_latency_ms': statistics.mean(all_times) if all_times else 0
        }

    def run_tpc_h_benchmark(self, iterations=10):
        """Run TPC-H like analytical queries benchmark"""
        print(f"\n{'='*60}")
        print(f"Starting TPC-H like benchmark")
        print(f"Iterations: {iterations}")
        print(f"{'='*60}")

        conn = self.get_connection()
        queries = [
            ('Summary Report', self.tpc_h_query_1),
            ('Top Products', self.tpc_h_query_2),
            ('Customer Orders', self.tpc_h_query_3),
            ('Order Priority', self.tpc_h_query_4)
        ]

        results = {}

        for query_name, query_func in queries:
            times = []
            print(f"\nRunning {query_name}...")

            for i in range(iterations):
                elapsed = query_func(conn)
                if elapsed > 0:
                    times.append(elapsed)
                print(f"  Iteration {i+1}: {elapsed:.2f} ms")

            if times:
                results[query_name] = {
                    'avg_ms': statistics.mean(times),
                    'min_ms': min(times),
                    'max_ms': max(times),
                    'median_ms': statistics.median(times)
                }

        conn.close()

        print(f"\n\nTPC-H Like Results:")
        print(f"{'='*60}")
        for query_name, stats in results.items():
            print(f"{query_name}:")
            print(f"  Average: {stats['avg_ms']:.2f} ms")
            print(f"  Median:  {stats['median_ms']:.2f} ms")
            print(f"  Min:     {stats['min_ms']:.2f} ms")
            print(f"  Max:     {stats['max_ms']:.2f} ms")

        self.results['tpc_h_like'] = results

    def save_results(self):
        """Save benchmark results to JSON file"""
        filename = f"tpc_benchmark_results_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
        with open(filename, 'w') as f:
            json.dump(self.results, f, indent=2, default=str)
        print(f"\nResults saved to {filename}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description='TPC-like Database Benchmark')
    parser.add_argument('--host', default='localhost', help='MySQL host')
    parser.add_argument('--port', type=int, default=3306, help='MySQL port')
    parser.add_argument('--database', default='benchmark_db', help='Database name')
    parser.add_argument('--user', default='benchmark_user', help='Database user')
    parser.add_argument('--password', default='benchmark_pass', help='Database password')
    parser.add_argument('--tpc-c-duration', type=int, default=60, help='TPC-C benchmark duration in seconds')
    parser.add_argument('--tpc-c-threads', type=int, default=4, help='TPC-C concurrent threads')
    parser.add_argument('--tpc-h-iterations', type=int, default=10, help='TPC-H query iterations')
    parser.add_argument('--skip-tpc-c', action='store_true', help='Skip TPC-C benchmark')
    parser.add_argument('--skip-tpc-h', action='store_true', help='Skip TPC-H benchmark')

    args = parser.parse_args()

    benchmark = TPCBenchmark(
        host=args.host,
        port=args.port,
        database=args.database,
        user=args.user,
        password=args.password
    )

    benchmark.results['start_time'] = datetime.now()

    try:
        if not args.skip_tpc_c:
            benchmark.run_tpc_c_benchmark(
                duration_seconds=args.tpc_c_duration,
                threads=args.tpc_c_threads
            )

        if not args.skip_tpc_h:
            benchmark.run_tpc_h_benchmark(iterations=args.tpc_h_iterations)

        benchmark.results['end_time'] = datetime.now()
        benchmark.save_results()

    except Exception as e:
        print(f"Error running benchmark: {e}")
        print("\nMake sure MySQL is running with: docker compose up -d")