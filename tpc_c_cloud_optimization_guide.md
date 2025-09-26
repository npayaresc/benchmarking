# TPC-C Cloud Performance Optimization Guide

## 🚨 Problem: TPC-C is 25x Slower on Cloud vs Local

**Local**: 223.17 TPS
**Cloud**: 8.94 TPS
**Gap**: 96% performance loss

## 🔍 Root Cause Analysis

### 1. **Distributed Transaction Overhead** (Primary Issue)
The cloud cluster shows 16 partitions (`benchmark_db_0` to `benchmark_db_15`). Each TPC-C transaction potentially touches multiple shards:

```
Order Creation → Shard 3
Order Items → Shards 5, 8, 12
Stock Update → Shards 1, 7, 9
= 6 shards coordinated = HIGH LATENCY
```

**Local**: Single node, all in-memory, no coordination
**Cloud**: 2-phase commit across multiple nodes

### 2. **Network Latency Amplification**
TPC-C requires multiple round-trips per transaction:
- Step 1: INSERT order (200ms network)
- Step 2: Get LAST_INSERT_ID() (200ms network)
- Step 3: INSERT order_items with order_id (200ms network)
- Step 4: UPDATE stock quantities (200ms network)
- **Total**: 800ms+ for one transaction!

### 3. **Small Transaction Problem**
- **TPC-IoT**: Batches 500 records = 1 network round-trip for 500 ops
- **TPC-C**: Batches 1-5 items = 1 network round-trip for 1 transaction
- **Impact**: Network overhead dominates execution time

## 💡 Optimization Strategies

### Strategy 1: Reduce Shard Count (Most Effective)
```sql
-- Current: 16 partitions spreading data too thin
-- Optimal: 4-8 partitions for this workload size

-- Check current partitions:
SHOW PARTITIONS;

-- Consider recreating database with fewer partitions
```

### Strategy 2: Optimize Shard Keys
```sql
-- Current schema likely using random distribution
-- Better: Co-locate related data

CREATE TABLE orders (
    id BIGINT AUTO_INCREMENT,
    user_id INT,
    -- Use user_id as shard key to co-locate user's orders
    SHARD KEY (user_id)
);

CREATE TABLE order_items (
    order_id BIGINT,
    -- Use same shard key pattern
    SHARD KEY (order_id)
);
```

### Strategy 3: Implement Stored Procedures
```sql
-- Move multi-step logic to database to reduce round-trips
DELIMITER //
CREATE PROCEDURE create_order_optimized(
    IN p_user_id INT,
    IN p_items JSON
)
BEGIN
    DECLARE order_id BIGINT;

    -- All operations in single database call
    INSERT INTO orders (user_id, total_amount, status)
    VALUES (p_user_id, 0, 'pending');

    SET order_id = LAST_INSERT_ID();

    -- Batch insert items
    INSERT INTO order_items (order_id, product_id, quantity, price)
    SELECT order_id,
           JSON_EXTRACT(item, '$.product_id'),
           JSON_EXTRACT(item, '$.quantity'),
           JSON_EXTRACT(item, '$.price')
    FROM JSON_TABLE(p_items, '$[*]' COLUMNS(item JSON PATH '$')) AS jt;

    -- Update stock in same transaction
    UPDATE products p
    JOIN order_items oi ON p.id = oi.product_id
    SET p.stock_quantity = p.stock_quantity - oi.quantity
    WHERE oi.order_id = order_id;
END //
DELIMITER ;
```

### Strategy 4: Async Processing Pattern
```python
# Instead of synchronous order → items → stock
# Use async pattern with queue

def optimized_tpc_c_order(conn):
    # Step 1: Bulk insert orders WITHOUT waiting for IDs
    cursor.executemany(
        "INSERT INTO orders (user_id, total_amount, status, batch_id) VALUES (%s, %s, %s, %s)",
        [(user_id, amount, 'pending', batch_id) for _ in range(100)]
    )

    # Step 2: Async process order items by batch_id
    cursor.execute(
        "INSERT INTO order_items SELECT ... WHERE batch_id = %s",
        (batch_id,)
    )

    # Step 3: Bulk update stock
    cursor.execute(
        "UPDATE products SET stock_quantity = ... WHERE id IN (...)"
    )
```

### Strategy 5: Connection Optimization
```python
# Current: 6 connections might cause contention
# Better: Match partition count

pool_size = 16  # One connection per partition

# Also enable connection multiplexing
conn = singlestoredb.connect(
    host=host,
    pool_size=16,
    max_idle_time=60,
    compress=True  # Enable compression for cloud
)
```

## 📊 Expected Improvements

| Optimization | Expected TPS | Improvement |
|-------------|--------------|-------------|
| Current | 8.94 | Baseline |
| Reduce to 4 shards | ~35 TPS | 4x |
| Add stored procedures | ~50 TPS | 5.5x |
| Optimize shard keys | ~40 TPS | 4.5x |
| Async processing | ~60 TPS | 7x |
| **Combined** | **~80-100 TPS** | **10x** |

## 🎯 Immediate Actions

### 1. Quick Win - Increase Batch Size
```python
# Current
self.batch_size = 50  # Too small for cloud latency

# Better
self.batch_size = 200  # Amortize network overhead
```

### 2. Reduce Transaction Steps
```python
# Instead of: Order → Get ID → Items → Stock (4 steps)
# Combine to: Order+Items → Stock (2 steps)

def optimized_new_order_batch(self, conn, batch_size=200):
    cursor = conn.cursor()

    # Pre-generate all order data with temporary IDs
    orders_and_items = self.prepare_batch_data(batch_size)

    # Single bulk operation
    cursor.execute("""
        INSERT INTO orders_with_items
        SELECT * FROM VALUES %s
    """, (orders_and_items,))

    # Single stock update
    cursor.execute("""
        UPDATE products p
        JOIN orders_with_items oi USING (product_id)
        SET stock_quantity = stock_quantity - oi.quantity
    """)
```

### 3. Test with Fewer Partitions
Unfortunately, changing partition count requires recreating the database, but this would likely give the biggest improvement.

## 🏁 Conclusion

TPC-C's poor cloud performance is due to:
1. **16-way distributed coordination** overhead
2. **Multiple network round-trips** per transaction
3. **Small batch sizes** that can't amortize latency
4. **Complex referential integrity** across shards

The optimizations above, especially reducing shard count and using stored procedures, could improve performance by 5-10x, bringing cloud TPC-C closer to 80-100 TPS.

**Key Insight**: TPC-C is the worst-case scenario for distributed databases because it combines small transactions with strong consistency requirements. This is why modern cloud databases often recommend different patterns (event sourcing, CQRS) for OLTP workloads.