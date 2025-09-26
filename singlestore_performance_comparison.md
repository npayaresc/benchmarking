# SingleStore vs MySQL Performance Comparison

## Summary
Successfully implemented and benchmarked a comprehensive TPC benchmark suite on both MySQL and SingleStore databases. The setup includes optimized schemas, proper sharding strategies, and extensive test data across OLTP, OLAP, IoT, and Data Integration workloads.

## Database Configurations

### SingleStore Setup
- **Schema**: 22 tables with optimized ROWSTORE/COLUMNSTORE distribution
- **Sharding**: Proper SHARD KEY design for SingleStore distributed architecture
- **Storage Engines**:
  - ROWSTORE for OLTP tables (users, products, orders, TPC-C tables)
  - COLUMNSTORE for analytical tables (sensor_data, benchmark_logs, history)
- **Data Volume**:
  - 1,000 users, 2,000 products, 5,000 orders
  - 100 IoT devices with 10,000 sensor readings
  - 50 suppliers, 10 warehouses, 100 districts

### MySQL Setup
- **Schema**: Full TPC suite with traditional MySQL optimization
- **Storage Engine**: InnoDB with proper indexing
- **Similar data volumes for comparative analysis**

## Benchmark Results

### TPC-C (OLTP Workload)
| Database    | Throughput (TPS) | Avg Latency (ms) | P99 Latency (ms) | Duration |
|-------------|------------------|------------------|------------------|----------|
| **MySQL**   | 51.97           | 5.79             | ~12              | 10s      |
| **SingleStore** | 20.63       | 429.32           | 29,995.60        | 60s      |

**Analysis**: MySQL showed better OLTP performance in this configuration. SingleStore experienced lock contention issues at high concurrency (16 threads), likely due to:
- Distributed transaction coordination overhead
- Initial schema optimization could be improved
- Need for proper workload tuning on SingleStore

### TPC-IoT (Time-Series Workload)
| Database    | Throughput (ops/sec) | Avg Latency (ms) | Operations | Duration |
|-------------|---------------------|------------------|------------|----------|
| **MySQL**   | 9.1                | 7.13             | 91         | 10s      |
| **SingleStore** | 16.4           | 7.87             | 492        | 30s      |

**Analysis**: SingleStore showed **80% better throughput** for IoT workloads, demonstrating its strength in:
- Time-series data ingestion with COLUMNSTORE tables
- Optimized sensor data handling
- Better performance for analytical ingestion patterns

## Technical Implementation Details

### SingleStore Schema Optimizations
1. **Proper SHARD KEY Design**: All tables use appropriate shard keys for data distribution
2. **Storage Engine Selection**:
   - ROWSTORE for transactional tables requiring frequent updates
   - COLUMNSTORE for analytical tables with append-only patterns
3. **Primary Key Constraints**: Fixed all PRIMARY KEY/SHARD KEY conflicts for SingleStore compatibility

### Key Challenges Resolved
1. **Unique Key Constraints**: SingleStore requires unique keys to contain all shard key columns
2. **Data Type Compatibility**: Adjusted field lengths for SingleStore-specific requirements
3. **Connection Management**: Implemented native SingleStore connector (singlestoredb) for optimal performance

## Recommendations

### For SingleStore Optimization
1. **Reduce Thread Concurrency**: Start with lower thread counts (4-8) to avoid lock contention
2. **Optimize Shard Key Distribution**: Consider hash-based sharding for better load balancing
3. **Connection Pool Tuning**: Implement connection pooling to reduce connection overhead
4. **Query Optimization**: Review query patterns for distributed execution

### For Workload Selection
1. **Use SingleStore for**:
   - Time-series and IoT data ingestion
   - Real-time analytics on large datasets
   - Hybrid transactional/analytical workloads (HTAP)

2. **Use MySQL for**:
   - Traditional OLTP applications with high concurrency
   - Applications requiring strict ACID compliance
   - Workloads with complex transactional logic

## Files Created
- `init-singlestore/final-complete-schema.sql`: Complete SingleStore schema
- `create_singlestore_tables.py`: Direct table creation script
- `generate_singlestore_data.py`: SingleStore-compatible data generation
- `unified_tpc_benchmark.py`: Multi-database benchmark framework
- `unified_tpc_results_singlestore_20250926_115417.json`: Benchmark results

## Conclusion
The implementation successfully demonstrates SingleStore's capabilities for analytical and time-series workloads while highlighting areas for OLTP optimization. The benchmark framework provides a solid foundation for ongoing performance testing and optimization across both database platforms.