#!/usr/bin/env python3
"""
Environment-aware benchmark script
Runs benchmarks on both local and cloud SingleStore instances
"""

import argparse
import subprocess
import json
from datetime import datetime
from cloud_connector import SingleStoreConnector
import os

def run_benchmark(environment, threads=4, duration=60, iot_duration=30):
    """Run benchmark on specified environment"""

    print("=" * 80)
    print(f"RUNNING BENCHMARK ON {environment.upper()} SINGLESTORE")
    print("=" * 80)

    # Get connector for environment
    connector = SingleStoreConnector(environment)

    # Test connection first
    if not connector.test_connection():
        print(f"❌ Cannot connect to {environment}. Skipping benchmark.")
        return None

    # Get benchmark arguments
    benchmark_args = [
        'uv', 'run', 'python', 'unified_tpc_benchmark.py',
        '--db-type', 'singlestore',
        '--host', connector.config['host'],
        '--port', str(connector.config['port']),
        '--database', connector.config['database'],
        '--user', connector.config['user'],
        '--password', connector.config['password'],
        '--tpc-c-duration', str(duration),
        '--tpc-c-threads', str(threads),
        '--tpc-iot-duration', str(iot_duration)
    ]

    print(f"Running benchmark with {threads} threads for {duration}s...")

    try:
        result = subprocess.run(benchmark_args, capture_output=True, text=True)

        if result.returncode == 0:
            print("✅ Benchmark completed successfully!")

            # Find the results file (most recent)
            import glob
            result_files = glob.glob(f"unified_tpc_results_singlestore_*.json")
            if result_files:
                latest_file = max(result_files, key=os.path.getctime)

                # Load and return results
                with open(latest_file, 'r') as f:
                    results = json.load(f)
                    results['environment'] = environment
                    results['config'] = {
                        'host': connector.config['host'],
                        'database': connector.config['database'],
                        'threads': threads,
                        'duration': duration
                    }
                    return results
        else:
            print(f"❌ Benchmark failed: {result.stderr}")
            return None

    except Exception as e:
        print(f"❌ Error running benchmark: {e}")
        return None

def compare_results(local_results, cloud_results):
    """Compare local vs cloud benchmark results"""

    print("\n" + "=" * 80)
    print("PERFORMANCE COMPARISON: LOCAL vs CLOUD")
    print("=" * 80)

    if not local_results or not cloud_results:
        print("⚠ Cannot compare - missing results for one or both environments")
        return

    # TPC-C Comparison
    print("\n📊 TPC-C (OLTP) Performance:")
    print("-" * 60)

    local_tpcc = local_results.get('tpc_c', {})
    cloud_tpcc = cloud_results.get('tpc_c', {})

    if local_tpcc and cloud_tpcc:
        local_tps = local_tpcc.get('throughput_tps', 0)
        cloud_tps = cloud_tpcc.get('throughput_tps', 0)
        local_latency = local_tpcc.get('avg_latency_ms', 0)
        cloud_latency = cloud_tpcc.get('avg_latency_ms', 0)
        local_p99 = local_tpcc.get('p99_latency_ms', 0)
        cloud_p99 = cloud_tpcc.get('p99_latency_ms', 0)

        print(f"{'Metric':<25} {'Local':<15} {'Cloud':<15} {'Difference':<15}")
        print("-" * 70)
        print(f"{'Throughput (TPS)':<25} {local_tps:<15.2f} {cloud_tps:<15.2f} {((cloud_tps/local_tps-1)*100):+.1f}%" if local_tps > 0 else "N/A")
        print(f"{'Avg Latency (ms)':<25} {local_latency:<15.2f} {cloud_latency:<15.2f} {((cloud_latency/local_latency-1)*100):+.1f}%" if local_latency > 0 else "N/A")
        print(f"{'P99 Latency (ms)':<25} {local_p99:<15.2f} {cloud_p99:<15.2f} {((cloud_p99/local_p99-1)*100):+.1f}%" if local_p99 > 0 else "N/A")

    # TPC-IoT Comparison
    print("\n📊 TPC-IoT (Time-Series) Performance:")
    print("-" * 60)

    local_iot = local_results.get('tpc_iot', {})
    cloud_iot = cloud_results.get('tpc_iot', {})

    if local_iot and cloud_iot:
        local_ops = local_iot.get('throughput_ops', 0)
        cloud_ops = cloud_iot.get('throughput_ops', 0)
        local_iot_latency = local_iot.get('avg_latency_ms', 0)
        cloud_iot_latency = cloud_iot.get('avg_latency_ms', 0)

        print(f"{'Metric':<25} {'Local':<15} {'Cloud':<15} {'Difference':<15}")
        print("-" * 70)
        print(f"{'Throughput (ops/s)':<25} {local_ops:<15.2f} {cloud_ops:<15.2f} {((cloud_ops/local_ops-1)*100):+.1f}%" if local_ops > 0 else "N/A")
        print(f"{'Avg Latency (ms)':<25} {local_iot_latency:<15.2f} {cloud_iot_latency:<15.2f} {((cloud_iot_latency/local_iot_latency-1)*100):+.1f}%" if local_iot_latency > 0 else "N/A")

    # Configuration comparison
    print("\n⚙️ Configuration:")
    print("-" * 60)
    local_config = local_results.get('config', {})
    cloud_config = cloud_results.get('config', {})

    print(f"{'Environment':<20} {'Host':<50} {'Threads':<10}")
    print("-" * 80)
    print(f"{'Local':<20} {local_config.get('host', 'N/A'):<50} {local_config.get('threads', 'N/A'):<10}")
    print(f"{'Cloud':<20} {cloud_config.get('host', 'N/A'):<50} {cloud_config.get('threads', 'N/A'):<10}")

    # Save comparison results
    comparison = {
        'timestamp': datetime.now().isoformat(),
        'local_results': local_results,
        'cloud_results': cloud_results,
        'comparison_summary': {
            'tpc_c_throughput_difference_pct': ((cloud_tps/local_tps-1)*100) if local_tps > 0 and cloud_tps > 0 else None,
            'tpc_c_latency_difference_pct': ((cloud_latency/local_latency-1)*100) if local_latency > 0 and cloud_latency > 0 else None,
            'tpc_iot_throughput_difference_pct': ((cloud_ops/local_ops-1)*100) if local_ops > 0 and cloud_ops > 0 else None
        }
    }

    comparison_file = f"local_vs_cloud_comparison_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
    with open(comparison_file, 'w') as f:
        json.dump(comparison, f, indent=2)

    print(f"\n💾 Comparison results saved to: {comparison_file}")

def main():
    parser = argparse.ArgumentParser(description='Run benchmarks on SingleStore environments')
    parser.add_argument('--env', choices=['local', 'cloud', 'both'], default='both',
                        help='Environment to benchmark')
    parser.add_argument('--threads', type=int, default=4,
                        help='Number of threads for TPC-C')
    parser.add_argument('--duration', type=int, default=60,
                        help='Duration in seconds for TPC-C')
    parser.add_argument('--iot-duration', type=int, default=30,
                        help='Duration in seconds for TPC-IoT')
    parser.add_argument('--compare-only', action='store_true',
                        help='Only compare existing results, do not run new benchmarks')

    args = parser.parse_args()

    local_results = None
    cloud_results = None

    if not args.compare_only:
        if args.env in ['local', 'both']:
            print("🔄 Running LOCAL benchmark...")
            local_results = run_benchmark('local', args.threads, args.duration, args.iot_duration)

        if args.env in ['cloud', 'both']:
            print("🔄 Running CLOUD benchmark...")
            cloud_results = run_benchmark('cloud', args.threads, args.duration, args.iot_duration)

    # If we have results from both environments, compare them
    if args.env == 'both' and local_results and cloud_results:
        compare_results(local_results, cloud_results)
    elif args.compare_only:
        # Load most recent results for comparison
        import glob
        result_files = sorted(glob.glob("unified_tpc_results_singlestore_*.json"),
                            key=os.path.getctime, reverse=True)

        if len(result_files) >= 2:
            with open(result_files[0], 'r') as f:
                recent_results = json.load(f)
            with open(result_files[1], 'r') as f:
                older_results = json.load(f)

            print("Comparing two most recent benchmark results...")
            compare_results(older_results, recent_results)
        else:
            print("Need at least 2 result files for comparison")

if __name__ == "__main__":
    main()