# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a comprehensive TPC (Transaction Processing Performance Council) benchmark suite for **both MySQL and SingleStore** databases. The project implements multiple TPC benchmark types with database-specific optimizations:

- **TPC-C** (OLTP): Online Transaction Processing with order management
- **TPC-H** (Decision Support): Analytical queries on business data
- **TPC-DS** (Decision Support): Complex analytical queries with larger schemas
- **TPC-E** (OLTP Evolution): Financial trading system simulation
- **TPC-IoT** (Internet of Things): Time-series sensor data and device management
- **TPC-DI** (Data Integration): ETL/ELT operations and data warehouse loading

## Architecture

### Core Files Structure

- **`tpc_benchmark.py`**: Original TPC-C and TPC-H implementation (MySQL-only, legacy)
- **`comprehensive_tpc_benchmark.py`**: Main benchmark suite with all 6 TPC variants (MySQL-only)
- **`unified_tpc_benchmark.py`**: Unified benchmark supporting both MySQL and SingleStore
- **`database_adapter.py`**: Database abstraction layer for MySQL/SingleStore compatibility
- **`generate_tpc_data.py`**: Data generation utilities using Faker library
- **`generate_iot_di_data.py`**: IoT and DI specific data generation
- **`verify_setup.py`**: Database verification and health check script

### Database Schema Design

The database uses comprehensive schemas optimized for each database type:

**MySQL schemas** (`init/` directory):
- `01-init-benchmark.sql`: Basic setup and user creation
- `02-tpc-complete-schema.sql`: Core TPC-C and TPC-H tables
- `03-tpc-ds-schema.sql`: TPC-DS decision support schema
- `04-tpc-e-schema.sql`: TPC-E financial trading schema
- `05-tpc-iot-schema.sql`: IoT device management and time-series data
- `06-tpc-di-schema.sql`: Data integration and ETL control tables

**SingleStore schemas** (`init-singlestore/` directory):
- `01-create-database.sql`: Database creation with SingleStore optimizations
- `02-tpc-c-h-schema.sql`: ROWSTORE for OLTP, COLUMNSTORE for analytics
- `03-tpc-iot-schema.sql`: COLUMNSTORE for time-series data
- `04-tpc-di-etl-schema.sql`: Mixed storage for ETL workflows

### Key Architecture Patterns

1. **Database Adapter Pattern**: Unified interface for MySQL and SingleStore with optimizations for each
2. **Multi-threaded OLTP benchmarks**: TPC-C and TPC-E use ThreadPoolExecutor for concurrent transaction processing
3. **Time-series optimization**: IoT schema includes partitioning strategies and specialized indexes
4. **Storage Engine Optimization**:
   - SingleStore: ROWSTORE for OLTP, COLUMNSTORE for analytics
   - MySQL: InnoDB with appropriate indexes
5. **ETL workflow management**: DI schema provides comprehensive batch control, staging tables, and data quality tracking
6. **Connection pooling**: Each benchmark manages its own database connections with proper cleanup

## Common Commands

### Environment Setup

#### MySQL Setup
```bash
# Setup complete TPC environment for MySQL
./setup_tpc.sh

# Verify MySQL database setup and data volumes
uv run python verify_setup.py
```

#### SingleStore Setup
```bash
# Setup complete TPC environment for SingleStore
./setup_singlestore.sh

# Test SingleStore connection
uv run python test_singlestore_connection.py
```

### Running Benchmarks

#### MySQL Benchmarks
```bash
# Run comprehensive benchmark suite for MySQL (all 6 TPC variants)
uv run python comprehensive_tpc_benchmark.py --port 3307

# Run specific benchmarks with custom parameters
uv run python comprehensive_tpc_benchmark.py --tpc-c-duration 60 --tpc-iot-duration 45 --skip-tpc-ds
```

#### SingleStore Benchmarks
```bash
# Run unified benchmark (auto-detects SingleStore)
uv run python unified_tpc_benchmark.py

# Explicitly specify SingleStore
uv run python unified_tpc_benchmark.py --db-type singlestore --tpc-c-threads 8
```

#### Cross-Database Comparison
```bash
# Run on MySQL
uv run python unified_tpc_benchmark.py --db-type mysql --port 3307

# Run on SingleStore
uv run python unified_tpc_benchmark.py --db-type singlestore --port 3306

# Generate additional test data (works for both databases)
uv run python generate_tpc_data.py --customers 5000 --products 2000 --orders 10000
uv run python generate_iot_di_data.py --iot-devices 200 --sensor-readings 50000
```

### Docker Operations
```bash
# Start MySQL container
docker compose up -d

# Stop MySQL container
docker compose down

# Check container status
docker compose ps

# Access MySQL shell
docker exec -it mysql-benchmark mysql -u benchmark_user -p benchmark_db
```

### Database Connection Details

#### MySQL (Docker)
- **Host**: localhost
- **Port**: 3307 (mapped from container port 3306)
- **Database**: benchmark_db
- **User**: benchmark_user
- **Password**: benchmark_pass
- **Root Password**: benchmark_root_pass

#### SingleStore (Docker)
- **Host**: localhost
- **Port**: 3306 (native port)
- **Database**: benchmark_db
- **User**: root
- **Password**: root
- **Studio UI**: http://localhost:8080

## Development Notes

### Benchmark Implementation Patterns
- Each benchmark class inherits connection management from a base pattern
- Transactions use proper commit/rollback handling with exception management
- Results are collected in standardized format with timing statistics
- All benchmarks save results to JSON files with timestamp naming

### Database Schema Conventions
- Primary keys use AUTO_INCREMENT with appropriate data types
- Foreign key relationships are properly defined with CASCADE options where appropriate
- Indexes are strategically placed for benchmark query optimization
- Time-series tables (IoT) include specialized partitioning comments for production use

### Error Handling
- Connection failures provide specific troubleshooting steps
- Schema validation checks for missing tables before benchmark execution
- Transaction rollback on errors prevents data corruption
- Comprehensive logging for debugging benchmark issues

### Performance Tuning
MySQL container is pre-configured with performance optimizations:
- InnoDB buffer pool: 2GB
- Connection limit: 1000
- Optimized log settings for benchmark workloads

## Extending the Benchmarks

When adding new TPC benchmark variants:
1. Create schema file in `init/` directory with appropriate naming
2. Implement benchmark class with standard transaction methods
3. Add integration to `comprehensive_tpc_benchmark.py`
4. Update `verify_setup.py` to include new table validation
5. Follow existing patterns for multi-threading and result collection