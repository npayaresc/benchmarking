#!/bin/bash

# TPC Benchmark Setup Script
# This script sets up the complete TPC benchmark environment

set -e

echo "=========================================="
echo "TPC Benchmark Setup"
echo "=========================================="

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed!"
    echo "Please install Docker Desktop from: https://www.docker.com/products/docker-desktop/"
    echo "Then run this script again."
    exit 1
fi

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running!"
    echo "Please start Docker Desktop and run this script again."
    exit 1
fi

echo "✓ Docker is installed and running"

# Step 1: Start MySQL container
echo ""
echo "Step 1: Starting MySQL container..."
docker compose up -d

# Wait for MySQL to be ready
echo "Waiting for MySQL to be ready..."
for i in {1..30}; do
    if docker exec mysql-benchmark mysql -u root -pbenchmark_root_pass -e "SELECT 1" > /dev/null 2>&1; then
        echo "✓ MySQL is ready!"
        break
    fi
    echo "  Waiting... ($i/30)"
    sleep 2
done

# Step 2: Apply the complete TPC schema
echo ""
echo "Step 2: Applying TPC schema..."
docker exec -i mysql-benchmark mysql -u root -pbenchmark_root_pass benchmark_db < init/02-tpc-complete-schema.sql
echo "✓ TPC schema applied"

# Step 3: Generate test data
echo ""
echo "Step 3: Generating test data..."
echo "This may take a few minutes..."

uv run python generate_tpc_data.py \
    --customers 1000 \
    --products 1000 \
    --orders 5000 \
    --history 10000 \
    --suppliers 50

echo "✓ Test data generated"

# Step 4: Verify setup
echo ""
echo "Step 4: Verifying database setup..."
docker exec mysql-benchmark mysql -u benchmark_user -pbenchmark_pass benchmark_db -e "
SELECT 'Table' as Type, TABLE_NAME as Name, TABLE_ROWS as 'Approximate Rows'
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'benchmark_db'
ORDER BY TABLE_ROWS DESC;
"

echo ""
echo "=========================================="
echo "✅ TPC Benchmark Setup Complete!"
echo "=========================================="
echo ""
echo "Database connection details:"
echo "  Host: localhost"
echo "  Port: 3306"
echo "  Database: benchmark_db"
echo "  User: benchmark_user"
echo "  Password: benchmark_pass"
echo ""
echo "To run benchmarks:"
echo "  uv run python tpc_benchmark.py"
echo ""
echo "To stop MySQL:"
echo "  docker compose down"
echo ""