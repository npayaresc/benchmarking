#!/bin/bash

# SingleStore TPC Benchmark Setup Script
# Sets up the TPC benchmark environment for SingleStore

set -e

echo "=========================================="
echo "SingleStore TPC Benchmark Setup"
echo "=========================================="

# Configuration
SINGLESTORE_HOST="localhost"
SINGLESTORE_PORT="3306"
SINGLESTORE_USER="root"
SINGLESTORE_PASSWORD="root"
SINGLESTORE_DATABASE="benchmark_db"

# Check if SingleStore is accessible
echo "Checking SingleStore connection..."
if mysql -h $SINGLESTORE_HOST -P $SINGLESTORE_PORT -u $SINGLESTORE_USER -p$SINGLESTORE_PASSWORD -e "SELECT 1" > /dev/null 2>&1; then
    echo "✓ SingleStore is accessible"
else
    echo "❌ Cannot connect to SingleStore!"
    echo "Please ensure SingleStore is running on $SINGLESTORE_HOST:$SINGLESTORE_PORT"
    exit 1
fi

# Step 1: Create database and apply schemas
echo ""
echo "Step 1: Creating database and applying schemas..."

# Create database
mysql -h $SINGLESTORE_HOST -P $SINGLESTORE_PORT -u $SINGLESTORE_USER -p$SINGLESTORE_PASSWORD < init-singlestore/01-create-database.sql
echo "✓ Database created"

# Apply TPC-C/H schema
mysql -h $SINGLESTORE_HOST -P $SINGLESTORE_PORT -u $SINGLESTORE_USER -p$SINGLESTORE_PASSWORD $SINGLESTORE_DATABASE < init-singlestore/02-tpc-c-h-schema.sql
echo "✓ TPC-C/H schema applied"

# Apply TPC-IoT schema
mysql -h $SINGLESTORE_HOST -P $SINGLESTORE_PORT -u $SINGLESTORE_USER -p$SINGLESTORE_PASSWORD $SINGLESTORE_DATABASE < init-singlestore/03-tpc-iot-schema.sql
echo "✓ TPC-IoT schema applied"

# Apply TPC-DI/ETL schema
mysql -h $SINGLESTORE_HOST -P $SINGLESTORE_PORT -u $SINGLESTORE_USER -p$SINGLESTORE_PASSWORD $SINGLESTORE_DATABASE < init-singlestore/04-tpc-di-etl-schema.sql
echo "✓ TPC-DI/ETL schema applied"

# Step 2: Generate test data
echo ""
echo "Step 2: Generating test data..."
echo "This may take a few minutes..."

# Generate data using the existing scripts with SingleStore connection
uv run python generate_tpc_data.py \
    --host $SINGLESTORE_HOST \
    --port $SINGLESTORE_PORT \
    --database $SINGLESTORE_DATABASE \
    --user $SINGLESTORE_USER \
    --password $SINGLESTORE_PASSWORD \
    --customers 5000 \
    --products 5000 \
    --orders 10000 \
    --history 20000 \
    --suppliers 100

echo "✓ Base TPC data generated"

# Generate IoT and DI data
uv run python generate_iot_di_data.py \
    --host $SINGLESTORE_HOST \
    --port $SINGLESTORE_PORT \
    --database $SINGLESTORE_DATABASE \
    --user $SINGLESTORE_USER \
    --password $SINGLESTORE_PASSWORD \
    --iot-devices 200 \
    --sensor-readings 50000 \
    --di-batches 10 \
    --customers-per-batch 2000

echo "✓ IoT and DI data generated"

# Step 3: Optimize SingleStore tables
echo ""
echo "Step 3: Optimizing SingleStore tables..."

mysql -h $SINGLESTORE_HOST -P $SINGLESTORE_PORT -u $SINGLESTORE_USER -p$SINGLESTORE_PASSWORD $SINGLESTORE_DATABASE << EOF
-- Optimize columnstore tables
OPTIMIZE TABLE sensor_data FLUSH;
OPTIMIZE TABLE history FLUSH;
OPTIMIZE TABLE store_sales FLUSH;
OPTIMIZE TABLE aggregated_metrics FLUSH;
OPTIMIZE TABLE device_events FLUSH;
OPTIMIZE TABLE data_quality_results FLUSH;
OPTIMIZE TABLE etl_job_executions FLUSH;
OPTIMIZE TABLE etl_performance_metrics FLUSH;
OPTIMIZE TABLE benchmark_logs FLUSH;

-- Update statistics
ANALYZE TABLE orders;
ANALYZE TABLE order_items;
ANALYZE TABLE sensor_data;
ANALYZE TABLE devices;
EOF

echo "✓ Tables optimized"

# Step 4: Verify setup
echo ""
echo "Step 4: Verifying SingleStore setup..."

mysql -h $SINGLESTORE_HOST -P $SINGLESTORE_PORT -u $SINGLESTORE_USER -p$SINGLESTORE_PASSWORD $SINGLESTORE_DATABASE -e "
SELECT
    TABLE_NAME as 'Table',
    TABLE_TYPE as 'Type',
    ENGINE as 'Storage',
    TABLE_ROWS as 'Rows (Approx)'
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = '$SINGLESTORE_DATABASE'
    AND TABLE_TYPE = 'BASE TABLE'
ORDER BY
    CASE ENGINE
        WHEN 'COLUMNSTORE' THEN 1
        WHEN 'ROWSTORE' THEN 2
        ELSE 3
    END,
    TABLE_ROWS DESC
LIMIT 20;
"

echo ""
echo "=========================================="
echo "✅ SingleStore TPC Benchmark Setup Complete!"
echo "=========================================="
echo ""
echo "Database connection details:"
echo "  Host: $SINGLESTORE_HOST"
echo "  Port: $SINGLESTORE_PORT"
echo "  Database: $SINGLESTORE_DATABASE"
echo "  User: $SINGLESTORE_USER"
echo "  Password: $SINGLESTORE_PASSWORD"
echo ""
echo "To run benchmarks:"
echo "  # Auto-detect database type:"
echo "  uv run python unified_tpc_benchmark.py"
echo ""
echo "  # Explicitly specify SingleStore:"
echo "  uv run python unified_tpc_benchmark.py --db-type singlestore"
echo ""
echo "  # Run with custom parameters:"
echo "  uv run python unified_tpc_benchmark.py --db-type singlestore --tpc-c-duration 60 --tpc-c-threads 8"
echo ""
echo "To compare with MySQL:"
echo "  # Run MySQL benchmark:"
echo "  uv run python unified_tpc_benchmark.py --db-type mysql --port 3307"
echo ""