# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Comprehensive TPC (Transaction Processing Performance Council) benchmark suite supporting **both MySQL and SingleStore** databases. Implements 6 TPC benchmark variants with database-specific optimizations for performance comparison.

**Supported Benchmarks:**
- **TPC-C** (OLTP): Order management transactions
- **TPC-H** (Analytics): Business intelligence queries
- **TPC-DS** (Decision Support): Complex analytical workloads
- **TPC-E** (Trading): Financial trading simulation
- **TPC-IoT** (Time-Series): IoT sensor data ingestion and analytics
- **TPC-DI** (Data Integration): ETL/ELT workflows

## Architecture

### Core Design Patterns

**1. Database Adapter Pattern** (`database_adapter.py`)
- Unified interface for MySQL and SingleStore with auto-detection
- Database-specific optimizations:
  - **SingleStore**: ROWSTORE for OLTP, COLUMNSTORE for analytics, shard keys for distributed queries
  - **MySQL**: InnoDB with strategic indexing
- Native connector support: Uses `singlestoredb` driver when available for better performance

**2. Evolution from Single-DB to Multi-DB Support**
- `tpc_benchmark.py`: Original MySQL-only implementation (legacy)
- `comprehensive_tpc_benchmark.py`: Full 6-benchmark suite for MySQL (legacy)
- `unified_tpc_benchmark.py`: **Current standard** - auto-detects database type and applies optimizations
- `optimized_cloud_benchmark.py`: SingleStore Cloud-specific with connection pooling
- `complete_optimized_benchmark.py`: Full suite with advanced connection pooling for cloud deployments

**3. Connection Pooling Architecture**
- Standard benchmarks: Single connection per operation
- Cloud-optimized benchmarks: Pre-warmed connection pools with context managers
- Pool sizing: 8-10 connections for cloud, automatic growth under load

**4. Storage Engine Strategy**
SingleStore uses specialized storage engines for workload types:
- ROWSTORE tables: `orders`, `order_items`, `customers`, `warehouses` (high-concurrency OLTP)
- COLUMNSTORE tables: `sensor_data`, `history`, `store_sales`, `aggregated_metrics` (analytical queries)
- Shard keys defined per table to ensure co-location of related data

### Schema Organization

**MySQL schemas** (`init/` directory):
- 6 sequential SQL files for complete TPC environment
- All tables use InnoDB engine

**SingleStore schemas** (`init-singlestore/` directory):
- Optimized for distributed execution with explicit storage directives
- `02-tpc-c-h-schema.sql`: Mixed ROWSTORE/COLUMNSTORE strategy
- `03-tpc-iot-schema.sql`: COLUMNSTORE with sort keys for time-series
- `04-tpc-di-etl-schema.sql`: ETL staging and control tables

### Configuration Management

**Environment Variables** (`.env` file):
- Supports local Docker and cloud SingleStore configurations
- Switch between environments by changing `ENVIRONMENT` variable
- Credentials stored here (never commit to version control)

**Key Distinction:**
- **Local MySQL**: Port 3307 (mapped from Docker container 3306)
- **Local SingleStore**: Port 3306 (native)
- **Cloud SingleStore**: Custom host/port from `.env`

## Common Commands

### Environment Setup

```bash
# MySQL Setup (Docker-based)
./setup_tpc.sh                           # Complete MySQL setup with data
docker compose up -d                     # Start MySQL only
docker compose down                      # Stop MySQL

# SingleStore Setup (assumes running instance)
./setup_singlestore.sh                   # Complete SingleStore setup with data

# Verify any database setup
uv run python verify_setup.py
```

### Running Benchmarks

#### Unified Benchmarks (Recommended)
```bash
# Auto-detect database and run benchmarks
uv run python unified_tpc_benchmark.py

# Explicitly specify database type
uv run python unified_tpc_benchmark.py --db-type mysql --port 3307
uv run python unified_tpc_benchmark.py --db-type singlestore --port 3306

# Custom duration and threading
uv run python unified_tpc_benchmark.py --tpc-c-duration 120 --tpc-c-threads 8
```

#### Cloud-Optimized Benchmarks (SingleStore Cloud)
```bash
# Using connection pooling for cloud deployment
uv run python optimized_cloud_benchmark.py \
  --host <cloud-host> \
  --user admin \
  --password <password> \
  --pool-size 10 \
  --batch-size 200

# Complete suite with all 6 benchmarks
uv run python complete_optimized_benchmark.py \
  --host <cloud-host> \
  --user admin \
  --password <password> \
  --tpc-c-duration 60 \
  --tpc-iot-duration 30
```

#### Data Generation
```bash
# Generate TPC-C/H data (works for both databases)
uv run python generate_tpc_data.py \
  --customers 5000 \
  --products 5000 \
  --orders 10000 \
  --port 3306

# Generate IoT and DI data
uv run python generate_iot_di_data.py \
  --iot-devices 200 \
  --sensor-readings 50000 \
  --port 3306

# Scale IoT data to 100x (for stress testing)
uv run python scale_tpc_iot_100x.py
```

### Database Access

```bash
# MySQL (Docker container)
docker exec -it mysql-benchmark mysql -u benchmark_user -pbenchmark_pass benchmark_db

# SingleStore (local or cloud)
mysql -h localhost -P 3306 -u root -proot benchmark_db
```

## Development Notes

### Adding New Benchmark Variants

1. **Add schema file** to appropriate `init/` or `init-singlestore/` directory
2. **Implement benchmark class** following existing patterns:
   - Inherit connection management from `UnifiedTPCBenchmark` or `OptimizedTPCBenchmark`
   - Use `DatabaseAdapter` methods for cross-database compatibility
   - Implement transaction methods with proper commit/rollback
3. **Update main runner** in `unified_tpc_benchmark.py` or equivalent
4. **Add verification** to `verify_setup.py` for new tables

### Database-Specific Query Patterns

When writing queries that work across both databases:

```python
# Use adapter methods for compatibility
timestamp_condition = self.adapter.format_timestamp_query('column_name', '1 HOUR')
random_query = self.adapter.get_random_row_query('table_name', 'id_column')

# Batch operations for SingleStore
if self.db_type == DatabaseType.SINGLESTORE:
    # Use larger batches (50-500 rows)
    cursor.executemany(query, large_batch)
else:
    # Use smaller batches for MySQL (10-100 rows)
    cursor.executemany(query, small_batch)
```

### Performance Optimization Patterns

**OLTP Workloads (TPC-C, TPC-E):**
- Use multi-threading (4-8 threads for local, 8-16 for cloud)
- Batch inserts/updates when possible
- Keep transactions small and focused
- For SingleStore: Leverage shard key co-location (warehouse_id, customer_id patterns)

**Analytical Workloads (TPC-H, TPC-DS):**
- Use fewer threads (2-4) to avoid resource contention
- SingleStore automatically parallelizes queries internally
- Prefer COLUMNSTORE tables for aggregations

**Time-Series Workloads (TPC-IoT):**
- High ingestion rate with batching (200-500 rows per batch)
- Use COLUMNSTORE with sort keys on timestamp columns
- 70/30 split between ingestion and analytics operations

### Connection Management

**Standard benchmarks:**
```python
conn = self.get_connection()  # Single connection
cursor = conn.cursor()
# ... operations ...
conn.commit()
conn.close()
```

**Cloud-optimized benchmarks:**
```python
with self.pool.get_connection() as conn:  # From pre-warmed pool
    cursor = conn.cursor()
    # ... operations ...
    conn.commit()
# Auto-returns connection to pool
```

### Result Output

All benchmarks save JSON results with timestamp naming:
- `unified_tpc_results_{database}_{timestamp}.json`
- `optimized_tpc_results_singlestore_{timestamp}.json`
- `complete_optimized_tpc_results_{timestamp}.json`

Results include:
- Throughput metrics (TPS, queries/sec, ops/sec)
- Latency statistics (avg, p99)
- Operation counts by type
- Duration and timestamps

## Key Files Reference

| File | Purpose | Use Case |
|------|---------|----------|
| `unified_tpc_benchmark.py` | Standard cross-database benchmark | Local MySQL vs SingleStore comparison |
| `optimized_cloud_benchmark.py` | Connection-pooled TPC-C + IoT | SingleStore Cloud with high concurrency |
| `complete_optimized_benchmark.py` | All 6 benchmarks with pooling | Comprehensive SingleStore Cloud testing |
| `database_adapter.py` | Database abstraction layer | Cross-database query compatibility |
| `generate_tpc_data.py` | TPC-C/H data generation | Initial data population |
| `generate_iot_di_data.py` | IoT and DI data generation | Time-series and ETL data |
| `verify_setup.py` | Database validation | Post-setup verification |

## Docker Configuration

MySQL container (`docker-compose.yml`) is tuned for benchmarking:
- InnoDB buffer pool: 2GB
- Max connections: 1000
- Log settings optimized for write-heavy workloads
- Port mapping: 3307 (host) → 3306 (container)

## Python Execution

All Python scripts must be executed with `uv run` per user configuration:
```bash
uv run python <script>.py [args]
```

Dependencies managed via `pyproject.toml`:
- `mysql-connector-python`: Standard MySQL/SingleStore connector
- `singlestoredb`: Native SingleStore driver (optional, better performance)
- `faker`: Test data generation
- `python-dotenv`: Environment configuration
