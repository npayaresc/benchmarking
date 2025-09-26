# SingleStore Local Performance Optimization Plan

## Current Performance Gap
- **MySQL**: 51.97 TPS
- **Local SingleStore**: 36.05 TPS (4 threads)
- **Performance Gap**: 31% slower than MySQL

## Root Cause Analysis

### 1. **Connection Overhead**
Current benchmark creates/closes connections frequently. MySQL benefits from lower connection overhead.

### 2. **Transaction Batching Issues**
SingleStore code doubles thread count (line 162) but this caused lock contention in previous tests.

### 3. **Query Pattern Inefficiency**
While the code has SingleStore-specific optimizations, it's still doing:
- Individual `lastrowid` calls
- Separate order total updates
- Multiple round-trips per transaction

### 4. **Lock Contention**
Previous results showed 30,000ms P99 latency with 8+ threads, indicating lock contention on shared resources.

## Optimization Strategy

### Phase 1: Connection Pool Implementation
```python
class ConnectionPool:
    def __init__(self, db_config, pool_size=8):
        self.pool = Queue(maxsize=pool_size)
        for _ in range(pool_size):
            conn = create_connection(db_config)
            # SingleStore optimizations
            cursor = conn.cursor()
            cursor.execute("SET SESSION autocommit=0")  # Explicit transactions
            cursor.execute("SET SESSION tx_isolation='READ-COMMITTED'")  # Lower isolation
            cursor.execute("SET SESSION innodb_lock_wait_timeout=5")  # Fast fail on locks
            cursor.close()
            self.pool.put(conn)
```

### Phase 2: Stored Procedure Optimization
Create SingleStore stored procedures to reduce round-trips:

```sql
DELIMITER //
CREATE PROCEDURE fast_new_order(
    IN p_user_id INT,
    IN p_product_ids JSON,
    IN p_quantities JSON
)
BEGIN
    DECLARE order_id BIGINT;
    DECLARE total_amount DECIMAL(10,2) DEFAULT 0;

    -- Single INSERT to get order_id
    INSERT INTO orders (user_id, total_amount, status, created_at)
    VALUES (p_user_id, 0, 'pending', NOW());

    SET order_id = LAST_INSERT_ID();

    -- Bulk operations using JSON_TABLE
    INSERT INTO order_items (order_id, product_id, quantity, price)
    SELECT
        order_id,
        JSON_EXTRACT(p_product_ids, CONCAT('$[', seq.idx, ']')),
        JSON_EXTRACT(p_quantities, CONCAT('$[', seq.idx, ']')),
        p.price
    FROM
        (SELECT 0 as idx UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) seq
        JOIN products p ON p.id = JSON_EXTRACT(p_product_ids, CONCAT('$[', seq.idx, ']'))
    WHERE
        seq.idx < JSON_LENGTH(p_product_ids)
        AND p.stock_quantity >= JSON_EXTRACT(p_quantities, CONCAT('$[', seq.idx, ']'));

    -- Update stock in batch
    UPDATE products p
    JOIN (
        SELECT
            JSON_EXTRACT(p_product_ids, CONCAT('$[', seq.idx, ']')) as prod_id,
            JSON_EXTRACT(p_quantities, CONCAT('$[', seq.idx, ']')) as qty
        FROM (SELECT 0 as idx UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) seq
        WHERE seq.idx < JSON_LENGTH(p_product_ids)
    ) items ON p.id = items.prod_id
    SET p.stock_quantity = p.stock_quantity - items.qty;

    -- Calculate and update total
    SELECT SUM(quantity * price) INTO total_amount
    FROM order_items WHERE order_id = order_id;

    UPDATE orders SET total_amount = total_amount WHERE id = order_id;

    SELECT order_id, total_amount;
END //
DELIMITER ;
```

### Phase 3: Schema Optimization
Review shard key distribution and table design:

```sql
-- Optimize orders table for better distribution
ALTER TABLE orders
ADD COLUMN shard_key INT GENERATED ALWAYS AS (user_id % 8) STORED,
ADD SHARD KEY (shard_key);

-- Create proper indexes
CREATE INDEX idx_products_stock ON products(stock_quantity, id);
CREATE INDEX idx_orders_user_status ON orders(user_id, status, created_at);
```

### Phase 4: Benchmark Configuration Tuning
```python
# Optimal settings for local SingleStore
SINGLESTORE_OPTIMIZATIONS = {
    'threads': 4,  # Don't double threads - causes contention
    'batch_size': 10,  # Smaller batches for OLTP
    'connection_pool_size': 8,
    'think_time_ms': 1,  # Minimal think time
    'use_stored_procedures': True,
    'transaction_isolation': 'READ-COMMITTED'
}
```

## Expected Performance Improvements

| Optimization | Current TPS | Target TPS | Improvement |
|-------------|-------------|------------|-------------|
| Baseline | 36.05 | 36.05 | - |
| Connection pooling | 36.05 | ~42 | +15% |
| Stored procedures | ~42 | ~48 | +15% |
| Schema optimization | ~48 | ~52 | +8% |
| **Combined target** | **36.05** | **~52 TPS** | **+44%** |

This would bring SingleStore performance to **100%+ of MySQL** (52 vs 51.97 TPS).

## Implementation Priority

1. **High Impact**: Connection pooling and stored procedures
2. **Medium Impact**: Schema optimization and indexing
3. **Low Impact**: Configuration tuning

## Next Steps

1. Implement connection pooling in unified benchmark
2. Create and test stored procedures
3. Run comparative benchmarks
4. Optimize based on profiling results