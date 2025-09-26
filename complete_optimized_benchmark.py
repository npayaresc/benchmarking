#!/usr/bin/env python3
"""
Complete Optimized TPC Benchmark Suite for SingleStore Cloud
Includes all TPC benchmarks: TPC-C, TPC-H, TPC-DS, TPC-E, TPC-IoT, TPC-DI
With connection pooling and batch operations for maximum performance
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

class CompleteOptimizedTPCBenchmark:
    """Complete TPC Benchmark Suite with all optimizations"""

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
    # TPC-C BENCHMARK (OLTP)
    # =============================================

    def tpc_c_new_order_batch(self, conn, batch_operations):
        """Optimized TPC-C New Order with proper schema and shard co-location"""
        cursor = conn.cursor()

        try:
            # Get random warehouses for this batch (staying within same shard)
            cursor.execute("SELECT w_id FROM warehouses ORDER BY RAND() LIMIT %s", (min(3, len(batch_operations))))
            warehouse_ids = [row[0] for row in cursor.fetchall()]

            if not warehouse_ids:
                return 0

            # Process orders warehouse by warehouse (shard by shard)
            total_processed = 0

            for w_id in warehouse_ids:
                # Get customers and districts for this warehouse
                cursor.execute("""
                    SELECT c_id, c_d_id FROM customers
                    WHERE c_w_id = %s
                    ORDER BY RAND() LIMIT %s
                """, (w_id, len(batch_operations) // len(warehouse_ids) + 1))
                customers = cursor.fetchall()

                if not customers:
                    continue

                # Get products with stock in this warehouse
                cursor.execute("""
                    SELECT s_i_id FROM stock
                    WHERE s_w_id = %s AND s_quantity > 10
                    ORDER BY RAND() LIMIT 20
                """, (w_id,))
                available_items = [row[0] for row in cursor.fetchall()]

                if not available_items:
                    continue

                # Create orders for this warehouse (all in same shard)
                orders_batch = []
                order_items_batch = []
                stock_updates_batch = []

                batch_size = min(len(batch_operations) // len(warehouse_ids), len(customers))

                for i in range(batch_size):
                    c_id, d_id = customers[i % len(customers)]
                    o_id = 3000 + random.randint(1, 10000)  # Generate order ID

                    num_items = random.randint(1, 5)
                    ol_cnt = num_items
                    total_amount = 0

                    # Create order record
                    orders_batch.append((
                        o_id, d_id, w_id, c_id,  # o_id, o_d_id, o_w_id, o_c_id
                        datetime.now(),  # o_entry_d
                        None,  # o_carrier_id
                        ol_cnt,  # o_ol_cnt
                        1,  # o_all_local
                        0,  # total_amount (will update)
                        'pending'  # status
                    ))

                    # Create order items for this order
                    for ol_number in range(1, num_items + 1):
                        i_id = random.choice(available_items)
                        quantity = random.randint(1, 5)

                        # Get current stock and price
                        cursor.execute("SELECT i_price FROM products WHERE i_id = %s", (i_id,))
                        price_row = cursor.fetchone()
                        price = price_row[0] if price_row else random.uniform(10.0, 100.0)

                        amount = price * quantity
                        total_amount += amount

                        order_items_batch.append((
                            o_id, d_id, w_id, ol_number, i_id,  # ol_o_id, ol_d_id, ol_w_id, ol_number, ol_i_id
                            w_id,  # ol_supply_w_id (same warehouse)
                            None,  # ol_delivery_d
                            quantity,  # ol_quantity
                            amount,  # ol_amount
                            f"S_DIST_{random.randint(1,10):02d}"  # ol_dist_info
                        ))

                        # Stock update (same warehouse = same shard)
                        stock_updates_batch.append((quantity, w_id, i_id))

                # Batch insert orders (all in same shard)
                if orders_batch:
                    cursor.executemany("""
                        INSERT INTO orders
                        (o_id, o_d_id, o_w_id, o_c_id, o_entry_d, o_carrier_id, o_ol_cnt, o_all_local, total_amount, status)
                        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                    """, orders_batch)

                # Batch insert order items (same shard as orders)
                if order_items_batch:
                    cursor.executemany("""
                        INSERT INTO order_items
                        (ol_o_id, ol_d_id, ol_w_id, ol_number, ol_i_id, ol_supply_w_id, ol_delivery_d, ol_quantity, ol_amount, ol_dist_info)
                        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                    """, order_items_batch)

                # Batch update stock (same shard)
                if stock_updates_batch:
                    cursor.executemany("""
                        UPDATE stock
                        SET s_quantity = GREATEST(0, s_quantity - %s)
                        WHERE s_w_id = %s AND s_i_id = %s
                    """, stock_updates_batch)

                total_processed += len(orders_batch)

            conn.commit()
            return total_processed

        except Exception as e:
            conn.rollback()
            print(f"TPC-C error: {e}")
            return 0
        finally:
            cursor.close()

    def tpc_c_payment_batch(self, conn, batch_operations):
        """Optimized TPC-C Payment with proper schema"""
        cursor = conn.cursor()

        try:
            # Get random warehouses for payment batch
            cursor.execute("SELECT w_id FROM warehouses ORDER BY RAND() LIMIT %s", (min(3, len(batch_operations))))
            warehouse_ids = [row[0] for row in cursor.fetchall()]

            if not warehouse_ids:
                return 0

            total_processed = 0

            for w_id in warehouse_ids:
                # Get customers for this warehouse (same shard)
                cursor.execute("""
                    SELECT c_id, c_d_id FROM customers
                    WHERE c_w_id = %s
                    ORDER BY RAND() LIMIT %s
                """, (w_id, len(batch_operations) // len(warehouse_ids) + 1))
                customers = cursor.fetchall()

                if not customers:
                    continue

                customer_updates = []
                warehouse_updates = []

                batch_size = min(len(batch_operations) // len(warehouse_ids), len(customers))

                for i in range(batch_size):
                    c_id, d_id = customers[i % len(customers)]
                    amount = random.uniform(10.0, 500.0)

                    # Update customer balance (same shard as warehouse)
                    customer_updates.append((
                        amount,  # payment amount to add to ytd_payment
                        amount,  # amount to subtract from balance
                        w_id, d_id, c_id
                    ))

                    # Update warehouse YTD (same shard)
                    warehouse_updates.append((amount, w_id))

                # Batch update customers in same shard
                if customer_updates:
                    cursor.executemany("""
                        UPDATE customers
                        SET c_ytd_payment = c_ytd_payment + %s,
                            c_balance = c_balance - %s,
                            c_payment_cnt = c_payment_cnt + 1
                        WHERE c_w_id = %s AND c_d_id = %s AND c_id = %s
                    """, customer_updates)

                # Update warehouse YTD (same shard)
                if warehouse_updates:
                    cursor.executemany("""
                        UPDATE warehouses
                        SET w_ytd = w_ytd + %s
                        WHERE w_id = %s
                    """, warehouse_updates)

                total_processed += len(customer_updates)

            conn.commit()
            return total_processed

        except Exception as e:
            conn.rollback()
            return 0
        finally:
            cursor.close()

    def run_tpc_c_optimized(self, duration=60, threads=4):
        """Run optimized TPC-C benchmark"""
        print(f"\n🏪 Starting TPC-C (OLTP) benchmark ({threads} threads, {duration}s)")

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

        print(f"✅ TPC-C completed: {throughput:.2f} TPS, {total_transactions} transactions")

    # =============================================
    # TPC-H BENCHMARK (Analytics)
    # =============================================

    def run_tpc_h_optimized(self, duration=30, threads=2):
        """Run optimized TPC-H analytical benchmark"""
        print(f"\n📊 Starting TPC-H (Analytics) benchmark ({threads} threads, {duration}s)")

        start_time = time.time()
        end_time = start_time + duration

        # TPC-H queries (simplified versions)
        queries = [
            # Q1: Pricing Summary Report
            """SELECT COUNT(*) as count, SUM(l_quantity) as sum_qty,
               AVG(l_quantity) as avg_qty, AVG(l_discount) as avg_disc
               FROM lineitem WHERE l_shipdate <= DATE_SUB(NOW(), INTERVAL 90 DAY)""",

            # Q2: Minimum Cost Supplier
            """SELECT s.s_name, s.s_address, s.s_phone, ps.ps_supplycost
               FROM suppliers s
               JOIN part_suppliers ps ON s.s_suppkey = ps.ps_suppkey
               WHERE ps.ps_availqty > 100
               ORDER BY ps.ps_supplycost LIMIT 100""",

            # Q3: Shipping Priority
            """SELECT o.id, o.user_id, o.total_amount, o.created_at
               FROM orders o
               JOIN customers c ON o.user_id = c.id
               WHERE o.status = 'pending'
               AND o.created_at < DATE_SUB(NOW(), INTERVAL 7 DAY)
               ORDER BY o.total_amount DESC LIMIT 10""",

            # Q4: Order Priority
            """SELECT o.status, COUNT(*) as order_count
               FROM orders o
               WHERE EXISTS (
                   SELECT 1 FROM order_items oi
                   WHERE oi.order_id = o.id
                   AND oi.quantity > 10
               )
               GROUP BY o.status""",

            # Q5: Local Supplier Volume
            """SELECT n.n_name, SUM(oi.quantity * oi.price) as revenue
               FROM nations n
               JOIN customers c ON c.id % 10 = n.n_nationkey
               JOIN orders o ON o.user_id = c.id
               JOIN order_items oi ON oi.order_id = o.id
               GROUP BY n.n_name
               ORDER BY revenue DESC LIMIT 5""",

            # Q6: Forecasting Revenue Change
            """SELECT SUM(oi.quantity * oi.price * (1 - o.id % 100 * 0.001)) as revenue
               FROM order_items oi
               JOIN orders o ON oi.order_id = o.id
               WHERE o.created_at BETWEEN DATE_SUB(NOW(), INTERVAL 365 DAY) AND NOW()
               AND oi.quantity < 24""",
        ]

        # Metrics
        total_queries = 0
        query_times = []
        lock = threading.Lock()

        def worker():
            nonlocal total_queries

            while time.time() < end_time:
                query = random.choice(queries)

                query_start = time.time()
                with self.pool.get_connection() as conn:
                    cursor = conn.cursor()
                    try:
                        cursor.execute(query)
                        results = cursor.fetchall()
                        query_time = (time.time() - query_start) * 1000

                        with lock:
                            total_queries += 1
                            query_times.append(query_time)
                    except Exception as e:
                        pass  # Query might fail on missing tables
                    finally:
                        cursor.close()

        # Run worker threads
        with ThreadPoolExecutor(max_workers=threads) as executor:
            futures = [executor.submit(worker) for _ in range(threads)]
            for future in as_completed(futures):
                future.result()

        actual_duration = time.time() - start_time
        queries_per_sec = total_queries / actual_duration

        self.results['tpc_h'] = {
            'total_queries': total_queries,
            'queries_per_second': queries_per_sec,
            'avg_query_time_ms': statistics.mean(query_times) if query_times else 0,
            'p99_query_time_ms': statistics.quantiles(query_times, n=100)[98] if query_times else 0,
            'duration': actual_duration
        }

        print(f"✅ TPC-H completed: {queries_per_sec:.2f} queries/s, {total_queries} queries")

    # =============================================
    # TPC-DS BENCHMARK (Decision Support)
    # =============================================

    def run_tpc_ds_optimized(self, duration=30, threads=2):
        """Run optimized TPC-DS decision support benchmark"""
        print(f"\n🛒 Starting TPC-DS (Decision Support) benchmark ({threads} threads, {duration}s)")

        start_time = time.time()
        end_time = start_time + duration

        # TPC-DS queries (simplified versions)
        queries = [
            # Customer demographics analysis
            """SELECT cd.cd_gender, cd.cd_education_status, COUNT(*) as cnt
               FROM customer_demographics cd
               GROUP BY cd.cd_gender, cd.cd_education_status
               ORDER BY cnt DESC LIMIT 100""",

            # Store sales analysis
            """SELECT s.s_store_name, SUM(ss.ss_sales_price) as revenue
               FROM store_sales ss
               JOIN store s ON ss.ss_store_sk = s.s_store_sk
               GROUP BY s.s_store_name
               ORDER BY revenue DESC LIMIT 10""",

            # Date dimension analysis
            """SELECT d.d_year, d.d_moy, COUNT(*) as sales_count
               FROM date_dim d
               JOIN store_sales ss ON d.d_date_sk = ss.ss_sold_date_sk
               WHERE d.d_year IN (2020, 2021, 2022)
               GROUP BY d.d_year, d.d_moy
               ORDER BY d.d_year, d.d_moy""",

            # Item analysis
            """SELECT i.i_category, i.i_class, COUNT(*) as item_count,
                      AVG(i.i_current_price) as avg_price
               FROM item i
               GROUP BY i.i_category, i.i_class
               ORDER BY item_count DESC LIMIT 50""",

            # Customer behavior
            """SELECT ca.ca_state, COUNT(DISTINCT ca.ca_customer_sk) as customer_count
               FROM customer_account ca
               WHERE ca.ca_active_ind = 'Y'
               GROUP BY ca.ca_state
               ORDER BY customer_count DESC LIMIT 10""",
        ]

        # Metrics
        total_queries = 0
        query_times = []
        lock = threading.Lock()

        def worker():
            nonlocal total_queries

            while time.time() < end_time:
                query = random.choice(queries)

                query_start = time.time()
                with self.pool.get_connection() as conn:
                    cursor = conn.cursor()
                    try:
                        cursor.execute(query)
                        results = cursor.fetchall()
                        query_time = (time.time() - query_start) * 1000

                        with lock:
                            total_queries += 1
                            query_times.append(query_time)
                    except Exception as e:
                        pass  # Query might fail on missing tables
                    finally:
                        cursor.close()

        # Run worker threads
        with ThreadPoolExecutor(max_workers=threads) as executor:
            futures = [executor.submit(worker) for _ in range(threads)]
            for future in as_completed(futures):
                future.result()

        actual_duration = time.time() - start_time
        queries_per_sec = total_queries / actual_duration

        self.results['tpc_ds'] = {
            'total_queries': total_queries,
            'queries_per_second': queries_per_sec,
            'avg_query_time_ms': statistics.mean(query_times) if query_times else 0,
            'p99_query_time_ms': statistics.quantiles(query_times, n=100)[98] if query_times else 0,
            'duration': actual_duration
        }

        print(f"✅ TPC-DS completed: {queries_per_sec:.2f} queries/s, {total_queries} queries")

    # =============================================
    # TPC-E BENCHMARK (Trading)
    # =============================================

    def run_tpc_e_optimized(self, duration=30, threads=3):
        """Run optimized TPC-E trading benchmark"""
        print(f"\n📈 Starting TPC-E (Trading) benchmark ({threads} threads, {duration}s)")

        start_time = time.time()
        end_time = start_time + duration

        # Metrics
        total_operations = 0
        trade_orders = 0
        trade_lookups = 0
        market_feeds = 0
        latencies = []
        lock = threading.Lock()

        def trade_order(conn):
            """Submit a trade order"""
            cursor = conn.cursor()
            try:
                # Get valid account IDs
                cursor.execute("SELECT ca_id FROM customer_account WHERE ca_active_ind = 'Y' LIMIT 50")
                account_ids = [row[0] for row in cursor.fetchall()]

                if not account_ids:
                    return 0

                # Get valid symbols
                cursor.execute("SELECT lt_s_symb FROM last_trade LIMIT 50")
                symbols = [row[0] for row in cursor.fetchall()]

                if not symbols:
                    return 0

                # Batch trade orders
                trades = []
                for _ in range(10):
                    trades.append((
                        random.choice(account_ids),  # account_id
                        random.choice(symbols),  # symbol
                        random.randint(100, 1000),  # quantity
                        random.uniform(50.0, 500.0),  # price
                        random.choice(['BUY', 'SELL']),  # trade_type
                        'PENDING'  # status
                    ))

                cursor.executemany(
                    """INSERT INTO trade (t_ca_id, t_s_symb, t_qty, t_bid_price,
                       t_trade_type, t_status) VALUES (%s, %s, %s, %s, %s, %s)""",
                    trades
                )
                conn.commit()
                return len(trades)
            except Exception as e:
                conn.rollback()
                return 0
            finally:
                cursor.close()

        def trade_lookup(conn):
            """Look up recent trades"""
            cursor = conn.cursor()
            try:
                cursor.execute(
                    """SELECT t_id, t_ca_id, t_s_symb, t_qty, t_bid_price
                       FROM trade
                       WHERE t_status = 'PENDING'
                       ORDER BY t_id DESC LIMIT 20"""
                )
                results = cursor.fetchall()
                return len(results)
            except:
                return 0
            finally:
                cursor.close()

        def market_feed(conn):
            """Update market prices"""
            cursor = conn.cursor()
            try:
                # Get existing symbols
                cursor.execute("SELECT lt_s_symb FROM last_trade LIMIT 20")
                symbols = [row[0] for row in cursor.fetchall()]

                if not symbols:
                    return 0

                # Update last trade prices
                updates = []
                for symbol in symbols:
                    updates.append((
                        random.uniform(50.0, 500.0),
                        random.randint(1000, 100000),  # volume
                        datetime.now(),
                        symbol
                    ))

                cursor.executemany(
                    """UPDATE last_trade
                       SET lt_price = %s, lt_volume = %s, lt_timestamp = %s
                       WHERE lt_s_symb = %s""",
                    updates
                )
                conn.commit()
                return len(updates)
            except Exception as e:
                conn.rollback()
                return 0
            finally:
                cursor.close()

        def worker():
            nonlocal total_operations, trade_orders, trade_lookups, market_feeds

            while time.time() < end_time:
                op_start = time.time()

                with self.pool.get_connection() as conn:
                    operation_type = random.choice(['trade_order', 'trade_lookup', 'market_feed'])

                    if operation_type == 'trade_order':
                        ops = trade_order(conn)
                        with lock:
                            trade_orders += ops
                    elif operation_type == 'trade_lookup':
                        ops = trade_lookup(conn)
                        with lock:
                            trade_lookups += ops
                    else:
                        ops = market_feed(conn)
                        with lock:
                            market_feeds += ops

                    op_time = (time.time() - op_start) * 1000
                    with lock:
                        total_operations += ops
                        if ops > 0:
                            latencies.append(op_time / ops)

        # Run worker threads
        with ThreadPoolExecutor(max_workers=threads) as executor:
            futures = [executor.submit(worker) for _ in range(threads)]
            for future in as_completed(futures):
                future.result()

        actual_duration = time.time() - start_time
        throughput = total_operations / actual_duration

        self.results['tpc_e'] = {
            'total_operations': total_operations,
            'throughput_ops': throughput,
            'trade_orders': trade_orders,
            'trade_lookups': trade_lookups,
            'market_feeds': market_feeds,
            'avg_latency_ms': statistics.mean(latencies) if latencies else 0,
            'p99_latency_ms': statistics.quantiles(latencies, n=100)[98] if latencies else 0,
            'duration': actual_duration
        }

        print(f"✅ TPC-E completed: {throughput:.2f} ops/s, {total_operations} operations")

    # =============================================
    # TPC-IoT BENCHMARK (Time-Series)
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
            return 0
        finally:
            cursor.close()

    def run_tpc_iot_optimized(self, duration=30, threads=3):
        """Run optimized TPC-IoT benchmark"""
        print(f"\n📡 Starting TPC-IoT (Time-Series) benchmark ({threads} threads, {duration}s)")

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
            'p99_latency_ms': statistics.quantiles(latencies, n=100)[98] if latencies else 0,
            'ingestion_count': ingestion_count,
            'analytics_count': analytics_count,
            'duration': actual_duration
        }

        print(f"✅ TPC-IoT completed: {throughput:.2f} ops/s, {total_operations} operations")

    # =============================================
    # TPC-DI BENCHMARK (Data Integration)
    # =============================================

    def run_tpc_di_optimized(self, duration=30, threads=2):
        """Run optimized TPC-DI data integration benchmark"""
        print(f"\n🔄 Starting TPC-DI (Data Integration) benchmark ({threads} threads, {duration}s)")

        start_time = time.time()
        end_time = start_time + duration

        # Metrics
        total_operations = 0
        etl_loads = 0
        transformations = 0
        aggregations = 0
        latencies = []
        lock = threading.Lock()

        def etl_load(conn):
            """Simulate ETL data loading"""
            cursor = conn.cursor()
            try:
                # Batch load staging customers
                staging_data = []
                for _ in range(50):
                    staging_data.append((
                        1,  # batch_id
                        f'CUST{random.randint(10000,99999)}',
                        f'TAX{random.randint(100000,999999)}',
                        f'First{random.randint(1,1000)}',
                        f'Last{random.randint(1,1000)}',
                        random.choice(['M', 'F']),
                        random.choice(['M', 'F']),
                        random.randint(1, 3),
                        '1990-01-01',
                        f'Address {random.randint(1,1000)}',
                        None,
                        '12345',
                        f'City{random.randint(1,100)}',
                        'CA',
                        'USA',
                        '555-1234',
                        None,
                        None,
                        f'user{random.randint(1,1000)}@email.com',
                        None,
                        0.08,
                        0.02,
                        f'AGENT{random.randint(1,10)}',
                        750,
                        100000,
                        f'Company{random.randint(1,100)}',
                        'NEW',
                        datetime.now(),
                        'ACTIVE',
                        None,
                        datetime.now()
                    ))

                cursor.executemany(
                    """INSERT INTO staging_customer (
                        sc_batch_id, sc_customer_id, sc_tax_id, sc_first_name, sc_last_name,
                        sc_middle_initial, sc_gender, sc_tier, sc_dob, sc_address_line1,
                        sc_address_line2, sc_postal_code, sc_city, sc_state_province, sc_country,
                        sc_phone_1, sc_phone_2, sc_phone_3, sc_email_1, sc_email_2,
                        sc_national_tax_rate, sc_local_tax_rate, sc_agent_id, sc_credit_rating,
                        sc_net_worth, sc_marketing_nameplate, sc_action_type, sc_action_ts,
                        sc_record_status, sc_error_message, sc_processed_at
                    ) VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)""",
                    staging_data
                )
                conn.commit()
                return len(staging_data)
            except:
                conn.rollback()
                return 0
            finally:
                cursor.close()

        def transformation(conn):
            """Simulate data transformation"""
            cursor = conn.cursor()
            try:
                # Transform staging data to production
                cursor.execute(
                    """UPDATE staging_customer
                       SET sc_record_status = 'PROCESSED',
                           sc_processed_at = NOW()
                       WHERE sc_record_status = 'ACTIVE'
                       AND sc_processed_at < DATE_SUB(NOW(), INTERVAL 1 MINUTE)
                       LIMIT 20"""
                )
                affected = cursor.rowcount
                conn.commit()
                return affected
            except:
                conn.rollback()
                return 0
            finally:
                cursor.close()

        def aggregation(conn):
            """Simulate data aggregation"""
            cursor = conn.cursor()
            try:
                # Calculate and store aggregated metrics
                metrics = []
                metric_types = ['customer_count', 'revenue', 'transactions', 'avg_order_value']

                for _ in range(10):
                    metrics.append((
                        datetime.now().date(),
                        random.choice(metric_types),
                        random.uniform(100.0, 1000.0),
                        random.uniform(50.0, 500.0),
                        random.uniform(500.0, 1500.0),
                        random.randint(10, 1000),
                        datetime.now(),
                        datetime.now()
                    ))

                cursor.executemany(
                    """INSERT INTO aggregated_metrics
                       (am_date, am_metric_type, am_avg_value, am_min_value,
                        am_max_value, am_count, am_created_at, am_updated_at)
                       VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                       ON DUPLICATE KEY UPDATE
                       am_avg_value = VALUES(am_avg_value),
                       am_updated_at = VALUES(am_updated_at)""",
                    metrics
                )
                conn.commit()
                return len(metrics)
            except:
                conn.rollback()
                return 0
            finally:
                cursor.close()

        def worker():
            nonlocal total_operations, etl_loads, transformations, aggregations

            while time.time() < end_time:
                op_start = time.time()

                with self.pool.get_connection() as conn:
                    operation_type = random.choice(['etl', 'transform', 'aggregate'])

                    if operation_type == 'etl':
                        ops = etl_load(conn)
                        with lock:
                            etl_loads += ops
                    elif operation_type == 'transform':
                        ops = transformation(conn)
                        with lock:
                            transformations += ops
                    else:
                        ops = aggregation(conn)
                        with lock:
                            aggregations += ops

                    op_time = (time.time() - op_start) * 1000
                    with lock:
                        total_operations += ops
                        if ops > 0:
                            latencies.append(op_time / ops)

        # Run worker threads
        with ThreadPoolExecutor(max_workers=threads) as executor:
            futures = [executor.submit(worker) for _ in range(threads)]
            for future in as_completed(futures):
                future.result()

        actual_duration = time.time() - start_time
        throughput = total_operations / actual_duration

        self.results['tpc_di'] = {
            'total_operations': total_operations,
            'throughput_ops': throughput,
            'etl_loads': etl_loads,
            'transformations': transformations,
            'aggregations': aggregations,
            'avg_latency_ms': statistics.mean(latencies) if latencies else 0,
            'p99_latency_ms': statistics.quantiles(latencies, n=100)[98] if latencies else 0,
            'duration': actual_duration
        }

        print(f"✅ TPC-DI completed: {throughput:.2f} ops/s, {total_operations} operations")

    # =============================================
    # MAIN BENCHMARK RUNNER
    # =============================================

    def run_full_benchmark(self, tpc_c_duration=60, tpc_c_threads=4,
                          tpc_h_duration=30, tpc_h_threads=2,
                          tpc_ds_duration=30, tpc_ds_threads=2,
                          tpc_e_duration=30, tpc_e_threads=3,
                          tpc_iot_duration=30, tpc_iot_threads=3,
                          tpc_di_duration=30, tpc_di_threads=2):
        """Run complete optimized TPC benchmark suite"""

        print("=" * 80)
        print("🚀 COMPLETE OPTIMIZED TPC BENCHMARK SUITE")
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

            # Run all TPC benchmarks
            self.run_tpc_c_optimized(tpc_c_duration, tpc_c_threads)
            self.run_tpc_h_optimized(tpc_h_duration, tpc_h_threads)
            self.run_tpc_ds_optimized(tpc_ds_duration, tpc_ds_threads)
            self.run_tpc_e_optimized(tpc_e_duration, tpc_e_threads)
            self.run_tpc_iot_optimized(tpc_iot_duration, tpc_iot_threads)
            self.run_tpc_di_optimized(tpc_di_duration, tpc_di_threads)

        except Exception as e:
            print(f"❌ Benchmark error: {e}")
            raise
        finally:
            self.results['end_time'] = datetime.now().isoformat()
            self.pool.close_all()

        # Save results
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        filename = f"complete_optimized_tpc_results_{timestamp}.json"

        with open(filename, 'w') as f:
            json.dump(self.results, f, indent=2)

        print(f"\n💾 Results saved to: {filename}")
        self.print_summary()

        return self.results

    def print_summary(self):
        """Print comprehensive benchmark summary"""
        print("\n" + "=" * 80)
        print("📊 COMPLETE TPC BENCHMARK RESULTS SUMMARY")
        print("=" * 80)

        if self.results.get('tpc_c'):
            tpc_c = self.results['tpc_c']
            print(f"\n🏪 TPC-C (OLTP):")
            print(f"   Throughput: {tpc_c.get('throughput_tps', 0):.2f} TPS")
            print(f"   Transactions: {tpc_c.get('total_transactions', 0)}")
            print(f"   Avg Latency: {tpc_c.get('avg_latency_ms', 0):.2f}ms")
            print(f"   P99 Latency: {tpc_c.get('p99_latency_ms', 0):.2f}ms")

        if self.results.get('tpc_h'):
            tpc_h = self.results['tpc_h']
            print(f"\n📊 TPC-H (Analytics):")
            print(f"   Throughput: {tpc_h.get('queries_per_second', 0):.2f} queries/s")
            print(f"   Total Queries: {tpc_h.get('total_queries', 0)}")
            print(f"   Avg Query Time: {tpc_h.get('avg_query_time_ms', 0):.2f}ms")
            print(f"   P99 Query Time: {tpc_h.get('p99_query_time_ms', 0):.2f}ms")

        if self.results.get('tpc_ds'):
            tpc_ds = self.results['tpc_ds']
            print(f"\n🛒 TPC-DS (Decision Support):")
            print(f"   Throughput: {tpc_ds.get('queries_per_second', 0):.2f} queries/s")
            print(f"   Total Queries: {tpc_ds.get('total_queries', 0)}")
            print(f"   Avg Query Time: {tpc_ds.get('avg_query_time_ms', 0):.2f}ms")

        if self.results.get('tpc_e'):
            tpc_e = self.results['tpc_e']
            print(f"\n📈 TPC-E (Trading):")
            print(f"   Throughput: {tpc_e.get('throughput_ops', 0):.2f} ops/s")
            print(f"   Total Operations: {tpc_e.get('total_operations', 0)}")
            print(f"   Trade Orders: {tpc_e.get('trade_orders', 0)}")
            print(f"   Avg Latency: {tpc_e.get('avg_latency_ms', 0):.2f}ms")

        if self.results.get('tpc_iot'):
            tpc_iot = self.results['tpc_iot']
            print(f"\n📡 TPC-IoT (Time-Series):")
            print(f"   Throughput: {tpc_iot.get('throughput_ops', 0):.2f} ops/s")
            print(f"   Operations: {tpc_iot.get('total_operations', 0)}")
            print(f"   Ingestion: {tpc_iot.get('ingestion_count', 0)}")
            print(f"   Analytics: {tpc_iot.get('analytics_count', 0)}")
            print(f"   Avg Latency: {tpc_iot.get('avg_latency_ms', 0):.2f}ms")

        if self.results.get('tpc_di'):
            tpc_di = self.results['tpc_di']
            print(f"\n🔄 TPC-DI (Data Integration):")
            print(f"   Throughput: {tpc_di.get('throughput_ops', 0):.2f} ops/s")
            print(f"   ETL Loads: {tpc_di.get('etl_loads', 0)}")
            print(f"   Transformations: {tpc_di.get('transformations', 0)}")
            print(f"   Aggregations: {tpc_di.get('aggregations', 0)}")
            print(f"   Avg Latency: {tpc_di.get('avg_latency_ms', 0):.2f}ms")

        print("\n" + "=" * 80)

def main():
    parser = argparse.ArgumentParser(description='Complete Optimized TPC Benchmark Suite')
    parser.add_argument('--host', default='localhost', help='Database host')
    parser.add_argument('--port', type=int, default=3306, help='Database port')
    parser.add_argument('--user', default='root', help='Database user')
    parser.add_argument('--password', default='root', help='Database password')
    parser.add_argument('--database', default='benchmark_db', help='Database name')
    parser.add_argument('--pool-size', type=int, default=8, help='Connection pool size')
    parser.add_argument('--batch-size', type=int, default=100, help='Batch operation size')

    # Duration arguments for each benchmark
    parser.add_argument('--tpc-c-duration', type=int, default=60, help='TPC-C duration (seconds)')
    parser.add_argument('--tpc-c-threads', type=int, default=4, help='TPC-C threads')
    parser.add_argument('--tpc-h-duration', type=int, default=30, help='TPC-H duration (seconds)')
    parser.add_argument('--tpc-h-threads', type=int, default=2, help='TPC-H threads')
    parser.add_argument('--tpc-ds-duration', type=int, default=30, help='TPC-DS duration (seconds)')
    parser.add_argument('--tpc-ds-threads', type=int, default=2, help='TPC-DS threads')
    parser.add_argument('--tpc-e-duration', type=int, default=30, help='TPC-E duration (seconds)')
    parser.add_argument('--tpc-e-threads', type=int, default=3, help='TPC-E threads')
    parser.add_argument('--tpc-iot-duration', type=int, default=30, help='TPC-IoT duration (seconds)')
    parser.add_argument('--tpc-iot-threads', type=int, default=3, help='TPC-IoT threads')
    parser.add_argument('--tpc-di-duration', type=int, default=30, help='TPC-DI duration (seconds)')
    parser.add_argument('--tpc-di-threads', type=int, default=2, help='TPC-DI threads')

    args = parser.parse_args()

    # Create optimized benchmark
    benchmark = CompleteOptimizedTPCBenchmark(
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
            tpc_h_duration=args.tpc_h_duration,
            tpc_h_threads=args.tpc_h_threads,
            tpc_ds_duration=args.tpc_ds_duration,
            tpc_ds_threads=args.tpc_ds_threads,
            tpc_e_duration=args.tpc_e_duration,
            tpc_e_threads=args.tpc_e_threads,
            tpc_iot_duration=args.tpc_iot_duration,
            tpc_iot_threads=args.tpc_iot_threads,
            tpc_di_duration=args.tpc_di_duration,
            tpc_di_threads=args.tpc_di_threads
        )
        print("\n🎉 Complete TPC benchmark suite finished successfully!")

    except KeyboardInterrupt:
        print("\n⚠ Benchmark interrupted by user")
    except Exception as e:
        print(f"\n❌ Benchmark failed: {e}")
        raise

if __name__ == "__main__":
    main()