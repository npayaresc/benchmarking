#!/usr/bin/env python3

import mysql.connector
import time
import random
import threading
import argparse
from datetime import datetime, timedelta
import json
import statistics
import uuid
from concurrent.futures import ThreadPoolExecutor, as_completed

class ComprehensiveTPCBenchmark:
    def __init__(self, host='localhost', port=3307, database='benchmark_db',
                 user='benchmark_user', password='benchmark_pass'):
        self.config = {
            'host': host,
            'port': port,
            'database': database,
            'user': user,
            'password': password,
            'autocommit': False
        }
        self.results = {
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
        return mysql.connector.connect(**self.config)

    def measure_query(self, conn, query, params=None, commit=False):
        cursor = conn.cursor()
        start = time.time()
        try:
            cursor.execute(query, params)
            if commit:
                conn.commit()
            results = cursor.fetchall() if cursor.with_rows else None
            elapsed = (time.time() - start) * 1000
            return elapsed, results
        except Exception as e:
            conn.rollback()
            print(f"Query error: {e}")
            return -1, None
        finally:
            cursor.close()

    # =============================================
    # TPC-DS BENCHMARK (Decision Support)
    # =============================================

    def tpc_ds_query_1(self, conn):
        """TPC-DS Query 1: Store Sales Analysis"""
        query = """
        SELECT
            s_store_sk,
            s_store_name,
            COUNT(*) as transaction_count,
            SUM(ss_net_paid) as total_sales,
            AVG(ss_net_paid) as avg_sale
        FROM store_sales ss
        JOIN store s ON ss.ss_store_sk = s.s_store_sk
        WHERE ss.ss_sold_date_sk >= (
            SELECT MAX(d_date_sk) - 90 FROM date_dim
        )
        GROUP BY s_store_sk, s_store_name
        ORDER BY total_sales DESC
        LIMIT 20
        """
        elapsed, results = self.measure_query(conn, query)
        return elapsed

    def tpc_ds_query_2(self, conn):
        """TPC-DS Query 2: Customer Demographics Analysis"""
        query = """
        SELECT
            cd_gender,
            cd_education_status,
            COUNT(*) as customer_count,
            AVG(ss_net_paid) as avg_purchase
        FROM customer c
        JOIN customer_demographics cd ON c.c_current_cdemo_sk = cd.cd_demo_sk
        JOIN store_sales ss ON c.c_customer_sk = ss.ss_customer_sk
        WHERE cd_gender IS NOT NULL
        GROUP BY cd_gender, cd_education_status
        ORDER BY customer_count DESC
        LIMIT 15
        """
        elapsed, results = self.measure_query(conn, query)
        return elapsed

    def tpc_ds_query_3(self, conn):
        """TPC-DS Query 3: Item Performance Analysis"""
        query = """
        SELECT
            i_category,
            i_brand,
            COUNT(DISTINCT ss_item_sk) as items_sold,
            SUM(ss_quantity) as total_quantity,
            SUM(ss_net_profit) as total_profit
        FROM item i
        JOIN store_sales ss ON i.i_item_sk = ss.ss_item_sk
        GROUP BY i_category, i_brand
        HAVING total_profit > 1000
        ORDER BY total_profit DESC
        LIMIT 25
        """
        elapsed, results = self.measure_query(conn, query)
        return elapsed

    def run_tpc_ds_benchmark(self, iterations=5):
        """Run TPC-DS Decision Support benchmark"""
        print(f"\n{'='*60}")
        print(f"Starting TPC-DS benchmark")
        print(f"Iterations: {iterations}")
        print(f"{'='*60}")

        conn = self.get_connection()
        queries = [
            ('Store Sales Analysis', self.tpc_ds_query_1),
            ('Customer Demographics', self.tpc_ds_query_2),
            ('Item Performance', self.tpc_ds_query_3)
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
        self.results['tpc_ds'] = results
        print(f"\nTPC-DS Results: {len(results)} queries completed")

    # =============================================
    # TPC-E BENCHMARK (OLTP Evolution)
    # =============================================

    def tpc_e_trade_lookup(self, conn):
        """TPC-E Trade Lookup Transaction"""
        start = time.time()
        cursor = conn.cursor()

        # Get random trade ID
        trade_id = random.randint(1, 1000)

        cursor.execute("""
            SELECT t_id, t_dts, t_st_id, t_tt_id, t_s_symb, t_qty, t_trade_price
            FROM trade
            WHERE t_id >= %s
            ORDER BY t_id
            LIMIT 10
        """, (trade_id,))

        cursor.fetchall()
        conn.commit()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def tpc_e_market_feed(self, conn):
        """TPC-E Market Feed Transaction"""
        start = time.time()
        cursor = conn.cursor()

        # Simulate market data update
        symbol = f"SYM{random.randint(1, 100):03d}"
        price = random.uniform(10, 500)
        volume = random.randint(100, 10000)

        cursor.execute("""
            INSERT INTO last_trade (lt_s_symb, lt_dts, lt_price, lt_open_price, lt_vol)
            VALUES (%s, NOW(), %s, %s, %s)
            ON DUPLICATE KEY UPDATE
            lt_dts = NOW(), lt_price = %s, lt_vol = %s
        """, (symbol, price, price * 0.98, volume, price, volume))

        conn.commit()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def tpc_e_customer_position(self, conn):
        """TPC-E Customer Position Transaction"""
        start = time.time()
        cursor = conn.cursor()

        customer_id = random.randint(1, 100)

        cursor.execute("""
            SELECT ca_id, ca_bal, ca_name
            FROM customer_account
            WHERE ca_c_id = %s
        """, (customer_id,))

        cursor.fetchall()
        conn.commit()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def run_tpc_e_benchmark(self, duration_seconds=60, threads=4):
        """Run TPC-E OLTP Evolution benchmark"""
        print(f"\n{'='*60}")
        print(f"Starting TPC-E benchmark")
        print(f"Duration: {duration_seconds}s, Threads: {threads}")
        print(f"{'='*60}")

        results = {
            'trade_lookup': [],
            'market_feed': [],
            'customer_position': []
        }

        def worker():
            conn = self.get_connection()
            end_time = time.time() + duration_seconds

            while time.time() < end_time:
                transaction_type = random.choice(['trade_lookup', 'market_feed', 'customer_position'])

                try:
                    if transaction_type == 'trade_lookup':
                        elapsed = self.tpc_e_trade_lookup(conn)
                        results['trade_lookup'].append(elapsed)
                    elif transaction_type == 'market_feed':
                        elapsed = self.tpc_e_market_feed(conn)
                        results['market_feed'].append(elapsed)
                    else:
                        elapsed = self.tpc_e_customer_position(conn)
                        results['customer_position'].append(elapsed)
                except Exception as e:
                    print(f"TPC-E transaction error: {e}")

                time.sleep(random.uniform(0.01, 0.03))

            conn.close()

        with ThreadPoolExecutor(max_workers=threads) as executor:
            futures = [executor.submit(worker) for _ in range(threads)]

            for i in range(duration_seconds):
                time.sleep(1)
                print(f"TPC-E Progress: {i+1}/{duration_seconds}s", end='\r')

            for future in as_completed(futures):
                future.result()

        # Calculate statistics
        all_times = results['trade_lookup'] + results['market_feed'] + results['customer_position']
        if all_times:
            self.results['tpc_e'] = {
                'total_transactions': len(all_times),
                'throughput_tps': len(all_times) / duration_seconds,
                'avg_latency_ms': statistics.mean(all_times),
                'p99_latency_ms': sorted(all_times)[int(len(all_times) * 0.99)] if len(all_times) > 10 else max(all_times)
            }

        print(f"\nTPC-E Results: {len(all_times)} transactions, {len(all_times)/duration_seconds:.2f} TPS")

    # =============================================
    # TPC-IOT BENCHMARK (Internet of Things)
    # =============================================

    def tpc_iot_sensor_ingestion(self, conn):
        """TPC-IoT Sensor Data Ingestion"""
        start = time.time()
        cursor = conn.cursor()

        # Get a random valid device ID
        cursor.execute("SELECT dev_id FROM devices ORDER BY RAND() LIMIT 1")
        result = cursor.fetchone()
        if not result:
            cursor.close()
            return -1  # No devices available
        device_id = result[0]

        metric_types = ['temperature', 'humidity', 'pressure', 'light', 'motion']

        # Batch insert sensor data
        sensor_data = []
        for _ in range(10):
            metric_type = random.choice(metric_types)
            unit = {'temperature': 'C', 'humidity': '%', 'pressure': 'Pa', 'light': 'lux', 'motion': 'bool'}[metric_type]
            sensor_data.append((
                device_id,
                datetime.now(),
                metric_type,
                random.uniform(0, 100),
                unit,
                random.choice(['good', 'poor'])
            ))

        cursor.executemany("""
            INSERT INTO sensor_data (sd_device_id, sd_timestamp, sd_metric_type,
                                   sd_value, sd_unit, sd_quality)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, sensor_data)

        conn.commit()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def tpc_iot_real_time_analytics(self, conn):
        """TPC-IoT Real-time Analytics Query"""
        start = time.time()
        cursor = conn.cursor()

        cursor.execute("""
            SELECT
                sd_device_id,
                sd_metric_type,
                COUNT(*) as reading_count,
                AVG(sd_value) as avg_value,
                MIN(sd_value) as min_value,
                MAX(sd_value) as max_value
            FROM sensor_data
            WHERE sd_timestamp >= DATE_SUB(NOW(), INTERVAL 1 HOUR)
            AND sd_quality = 'good'
            GROUP BY sd_device_id, sd_metric_type
            ORDER BY reading_count DESC
            LIMIT 20
        """)

        cursor.fetchall()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def tpc_iot_device_monitoring(self, conn):
        """TPC-IoT Device Health Monitoring"""
        start = time.time()
        cursor = conn.cursor()

        cursor.execute("""
            SELECT
                d.dev_id,
                d.dev_name,
                d.dev_status,
                dt.dt_name,
                l.loc_name,
                COUNT(de.de_id) as event_count
            FROM devices d
            JOIN device_types dt ON d.dev_type_id = dt.dt_id
            JOIN locations l ON d.dev_location_id = l.loc_id
            LEFT JOIN device_events de ON d.dev_id = de.de_device_id
                AND de.de_timestamp >= DATE_SUB(NOW(), INTERVAL 24 HOUR)
            WHERE d.dev_status IN ('active', 'error')
            GROUP BY d.dev_id, d.dev_name, d.dev_status, dt.dt_name, l.loc_name
            ORDER BY event_count DESC
            LIMIT 15
        """)

        cursor.fetchall()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def run_tpc_iot_benchmark(self, duration_seconds=60):
        """Run TPC-IoT Internet of Things benchmark"""
        print(f"\n{'='*60}")
        print(f"Starting TPC-IoT benchmark")
        print(f"Duration: {duration_seconds}s")
        print(f"{'='*60}")

        conn = self.get_connection()
        results = {
            'ingestion': [],
            'analytics': [],
            'monitoring': []
        }

        end_time = time.time() + duration_seconds
        operations = 0

        while time.time() < end_time:
            operation_type = random.choice(['ingestion', 'analytics', 'monitoring'])

            try:
                if operation_type == 'ingestion':
                    elapsed = self.tpc_iot_sensor_ingestion(conn)
                    results['ingestion'].append(elapsed)
                elif operation_type == 'analytics':
                    elapsed = self.tpc_iot_real_time_analytics(conn)
                    results['analytics'].append(elapsed)
                else:
                    elapsed = self.tpc_iot_device_monitoring(conn)
                    results['monitoring'].append(elapsed)

                operations += 1
            except Exception as e:
                print(f"TPC-IoT operation error: {e}")

            time.sleep(0.1)

        conn.close()

        # Calculate statistics
        all_times = results['ingestion'] + results['analytics'] + results['monitoring']
        if all_times:
            self.results['tpc_iot'] = {
                'total_operations': operations,
                'throughput_ops': operations / duration_seconds,
                'avg_latency_ms': statistics.mean(all_times),
                'ingestion_count': len(results['ingestion']),
                'analytics_count': len(results['analytics']),
                'monitoring_count': len(results['monitoring'])
            }

        print(f"\nTPC-IoT Results: {operations} operations, {operations/duration_seconds:.2f} ops/sec")

    # =============================================
    # TPC-DI BENCHMARK (Data Integration)
    # =============================================

    def tpc_di_batch_extract(self, conn):
        """TPC-DI Extract Operation"""
        start = time.time()
        cursor = conn.cursor()

        # Generate a unique batch number using timestamp and random component
        import uuid
        batch_number = int(str(int(time.time()))[-6:] + str(random.randint(100, 999)))

        # Simulate batch control creation
        cursor.execute("""
            INSERT INTO batch_control (bc_batch_number, bc_batch_date, bc_status, bc_phase)
            VALUES (%s, CURDATE(), 'RUNNING', 'EXTRACT')
        """, (batch_number,))

        batch_control_id = cursor.lastrowid

        # Simulate data extraction to staging
        for _ in range(50):
            cursor.execute("""
                INSERT INTO staging_customer (
                    sc_batch_id, sc_customer_id, sc_first_name, sc_last_name,
                    sc_email_1, sc_action_type, sc_action_ts
                ) VALUES (%s, %s, %s, %s, %s, 'NEW', NOW())
            """, (
                batch_control_id,
                f"CUST{random.randint(10000, 99999)}",
                f"FirstName{random.randint(1, 1000)}",
                f"LastName{random.randint(1, 1000)}",
                f"user{random.randint(1, 10000)}@example.com"
            ))

        conn.commit()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def tpc_di_data_transformation(self, conn):
        """TPC-DI Transform Operation"""
        start = time.time()
        cursor = conn.cursor()

        # Update staging records with transformation logic
        cursor.execute("""
            UPDATE staging_customer
            SET sc_record_status = 'PROCESSED',
                sc_processed_at = NOW()
            WHERE sc_record_status = 'PENDING'
            AND sc_batch_id > 0
            LIMIT 100
        """)

        conn.commit()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def tpc_di_data_quality_check(self, conn):
        """TPC-DI Data Quality Validation"""
        start = time.time()
        cursor = conn.cursor()

        # Check for data quality issues - using JOIN instead of subquery with LIMIT
        cursor.execute("""
            SELECT
                sc.sc_batch_id,
                COUNT(*) as total_records,
                SUM(CASE WHEN sc.sc_email_1 IS NULL THEN 1 ELSE 0 END) as missing_email,
                SUM(CASE WHEN sc.sc_first_name IS NULL THEN 1 ELSE 0 END) as missing_fname
            FROM staging_customer sc
            JOIN (
                SELECT bc_id FROM batch_control ORDER BY bc_id DESC LIMIT 5
            ) recent_batches ON sc.sc_batch_id = recent_batches.bc_id
            GROUP BY sc.sc_batch_id
        """)

        cursor.fetchall()
        cursor.close()

        elapsed = (time.time() - start) * 1000
        return elapsed

    def run_tpc_di_benchmark(self, iterations=20):
        """Run TPC-DI Data Integration benchmark"""
        print(f"\n{'='*60}")
        print(f"Starting TPC-DI benchmark")
        print(f"Iterations: {iterations}")
        print(f"{'='*60}")

        conn = self.get_connection()
        results = {
            'extract': [],
            'transform': [],
            'quality_check': []
        }

        for i in range(iterations):
            try:
                # Extract
                elapsed = self.tpc_di_batch_extract(conn)
                results['extract'].append(elapsed)

                # Transform
                elapsed = self.tpc_di_data_transformation(conn)
                results['transform'].append(elapsed)

                # Quality Check
                elapsed = self.tpc_di_data_quality_check(conn)
                results['quality_check'].append(elapsed)

                print(f"TPC-DI Progress: {i+1}/{iterations}", end='\r')

            except Exception as e:
                print(f"TPC-DI operation error: {e}")

        conn.close()

        # Calculate statistics
        if results['extract']:
            self.results['tpc_di'] = {
                'extract_avg_ms': statistics.mean(results['extract']) if results['extract'] else 0,
                'transform_avg_ms': statistics.mean(results['transform']) if results['transform'] else 0,
                'quality_check_avg_ms': statistics.mean(results['quality_check']) if results['quality_check'] else 0,
                'total_operations': len(results['extract']) + len(results['transform']) + len(results['quality_check'])
            }

        print(f"\nTPC-DI Results: {iterations} ETL cycles completed")

    def run_comprehensive_benchmark(self, **kwargs):
        """Run all TPC benchmarks"""
        self.results['start_time'] = datetime.now()

        print("="*80)
        print("COMPREHENSIVE TPC BENCHMARK SUITE")
        print("="*80)

        # Run existing TPC-C and TPC-H from the original benchmark
        if kwargs.get('run_tpc_c', True):
            from tpc_benchmark import TPCBenchmark
            legacy_benchmark = TPCBenchmark(
                host=self.config['host'],
                port=self.config['port'],
                database=self.config['database'],
                user=self.config['user'],
                password=self.config['password']
            )
            legacy_benchmark.run_tpc_c_benchmark(
                duration_seconds=kwargs.get('tpc_c_duration', 30),
                threads=kwargs.get('tpc_c_threads', 2)
            )
            self.results['tpc_c'] = legacy_benchmark.results.get('tpc_c_like', {})

        if kwargs.get('run_tpc_h', True):
            from tpc_benchmark import TPCBenchmark
            legacy_benchmark = TPCBenchmark(
                host=self.config['host'],
                port=self.config['port'],
                database=self.config['database'],
                user=self.config['user'],
                password=self.config['password']
            )
            legacy_benchmark.run_tpc_h_benchmark(
                iterations=kwargs.get('tpc_h_iterations', 5)
            )
            self.results['tpc_h'] = legacy_benchmark.results.get('tpc_h_like', {})

        # Run new benchmarks
        if kwargs.get('run_tpc_ds', True):
            self.run_tpc_ds_benchmark(kwargs.get('tpc_ds_iterations', 3))

        if kwargs.get('run_tpc_e', True):
            self.run_tpc_e_benchmark(
                duration_seconds=kwargs.get('tpc_e_duration', 30),
                threads=kwargs.get('tpc_e_threads', 2)
            )

        if kwargs.get('run_tpc_iot', True):
            self.run_tpc_iot_benchmark(kwargs.get('tpc_iot_duration', 30))

        if kwargs.get('run_tpc_di', True):
            self.run_tpc_di_benchmark(kwargs.get('tpc_di_iterations', 10))

        self.results['end_time'] = datetime.now()
        self.save_results()

    def save_results(self):
        """Save comprehensive benchmark results"""
        filename = f"comprehensive_tpc_results_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
        with open(filename, 'w') as f:
            json.dump(self.results, f, indent=2, default=str)
        print(f"\n{'='*80}")
        print(f"✅ COMPREHENSIVE RESULTS SAVED TO: {filename}")
        print(f"{'='*80}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description='Comprehensive TPC Benchmark Suite')
    parser.add_argument('--host', default='localhost', help='MySQL host')
    parser.add_argument('--port', type=int, default=3307, help='MySQL port')
    parser.add_argument('--database', default='benchmark_db', help='Database name')
    parser.add_argument('--user', default='benchmark_user', help='Database user')
    parser.add_argument('--password', default='benchmark_pass', help='Database password')

    # TPC-C parameters
    parser.add_argument('--tpc-c-duration', type=int, default=30, help='TPC-C duration in seconds')
    parser.add_argument('--tpc-c-threads', type=int, default=2, help='TPC-C threads')
    parser.add_argument('--skip-tpc-c', action='store_true', help='Skip TPC-C')

    # TPC-H parameters
    parser.add_argument('--tpc-h-iterations', type=int, default=5, help='TPC-H iterations')
    parser.add_argument('--skip-tpc-h', action='store_true', help='Skip TPC-H')

    # New benchmark parameters
    parser.add_argument('--tpc-ds-iterations', type=int, default=3, help='TPC-DS iterations')
    parser.add_argument('--skip-tpc-ds', action='store_true', help='Skip TPC-DS')

    parser.add_argument('--tpc-e-duration', type=int, default=30, help='TPC-E duration in seconds')
    parser.add_argument('--tpc-e-threads', type=int, default=2, help='TPC-E threads')
    parser.add_argument('--skip-tpc-e', action='store_true', help='Skip TPC-E')

    parser.add_argument('--tpc-iot-duration', type=int, default=30, help='TPC-IoT duration in seconds')
    parser.add_argument('--skip-tpc-iot', action='store_true', help='Skip TPC-IoT')

    parser.add_argument('--tpc-di-iterations', type=int, default=10, help='TPC-DI iterations')
    parser.add_argument('--skip-tpc-di', action='store_true', help='Skip TPC-DI')

    args = parser.parse_args()

    benchmark = ComprehensiveTPCBenchmark(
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

        run_tpc_h=not args.skip_tpc_h,
        tpc_h_iterations=args.tpc_h_iterations,

        run_tpc_ds=not args.skip_tpc_ds,
        tpc_ds_iterations=args.tpc_ds_iterations,

        run_tpc_e=not args.skip_tpc_e,
        tpc_e_duration=args.tpc_e_duration,
        tpc_e_threads=args.tpc_e_threads,

        run_tpc_iot=not args.skip_tpc_iot,
        tpc_iot_duration=args.tpc_iot_duration,

        run_tpc_di=not args.skip_tpc_di,
        tpc_di_iterations=args.tpc_di_iterations
    )