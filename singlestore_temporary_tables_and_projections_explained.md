# SingleStore: TEMPORARY TABLES and PROJECTIONS Explained

## Table of Contents
1. [TEMPORARY TABLES](#temporary-tables)
2. [PROJECTIONS](#projections)
3. [MATERIALIZED VIEWS](#materialized-views)
4. [Comparison: All Three Features](#comparison)
5. [Practical Examples](#practical-examples)

---

## TEMPORARY TABLES

### What Are Temporary Tables?

Temporary tables are **session-scoped tables** that exist only for the duration of a database connection. They are automatically dropped when the connection ends.

### Key Characteristics

#### 1. **Session-Scoped**
- Exist only for the duration of the client session
- Cannot be queried by other users
- Automatically dropped when the connection closes
- Multiple connections can create temporary tables with the same name (isolated per session)

#### 2. **Storage Types**

**Rowstore Temporary Tables (In-Memory):**
```sql
CREATE TEMPORARY TABLE temp_transactions (
    id INT,
    amount DECIMAL(10,2),
    date DATE,
    PRIMARY KEY (id),
    SHARD KEY (id)
);
```
- Stored **entirely in memory** for maximum speed
- Also persisted to disk for durability (backup)
- Fast reads and writes (millisecond latency)
- Best for small to medium datasets

**Columnstore Temporary Tables (On-Disk):**
```sql
CREATE TEMPORARY TABLE temp_analytics (
    customer_id INT,
    total_sales DECIMAL(15,2),
    region VARCHAR(50),
    SORT KEY (region, customer_id),
    SHARD KEY (customer_id)
);
```
- Stored **on disk** with columnar compression
- In-memory ingest buffer for fast writes
- Compressed columnar storage for efficient scans
- Best for analytical workloads with larger datasets

#### 3. **Global vs Regular Temporary Tables**

**Regular Temporary Tables:**
```sql
CREATE TEMPORARY TABLE my_temp_table (...);
```
- Session-scoped (private to connection)
- Automatically dropped on disconnect
- Can be columnstore or rowstore

**Global Temporary Tables:**
```sql
CREATE ROWSTORE GLOBAL TEMPORARY TABLE global_temp_table (
    session_id VARCHAR(100),
    data TEXT,
    PRIMARY KEY (session_id)
);
```
- **⚠️ Shared across all sessions** (all users can see the same data)
- **Must be dropped manually** (not automatic)
- **Only supported for ROWSTORE** (not columnstore)
- Useful for cross-session staging/coordination

### Storage and Durability

#### No Logging or Snapshots
- SingleStore **does not write logs** for temporary tables
- **Not replicated** to replica nodes
- **High availability disabled** (no automatic failover)
- Loss of data on connection drop or server restart

#### Memory/Disk Usage
- **Rowstore temporary tables**: Fully in memory + disk backup
- **Columnstore temporary tables**: Disk-based with memory cache
- Use `information_schema.tables` to monitor size:
```sql
SELECT
    table_name,
    table_type,
    ROUND(data_length / 1024 / 1024, 2) AS data_mb
FROM information_schema.tables
WHERE table_type = 'TEMPORARY'
    AND table_schema = DATABASE();
```

### Syntax and Examples

#### Creating Temporary Tables

**Basic Rowstore:**
```sql
CREATE TEMPORARY TABLE staging_orders (
    order_id INT,
    customer_name VARCHAR(100),
    order_total DECIMAL(10,2),
    PRIMARY KEY (order_id),
    SHARD KEY (order_id)
);
```

**Basic Columnstore:**
```sql
CREATE TEMPORARY TABLE temp_aggregates (
    product_id INT,
    sales_date DATE,
    total_quantity INT,
    revenue DECIMAL(15,2),
    SORT KEY (sales_date, product_id),
    SHARD KEY (product_id)
);
```

**From Query:**
```sql
-- Create temporary table from SELECT result
CREATE TEMPORARY TABLE high_value_customers AS
SELECT
    customer_id,
    SUM(order_total) AS lifetime_value
FROM orders
GROUP BY customer_id
HAVING lifetime_value > 10000;
```

#### Using Temporary Tables

```sql
-- Insert data
INSERT INTO staging_orders VALUES (1, 'John Doe', 150.00);

-- Query data
SELECT * FROM staging_orders WHERE order_total > 100;

-- Join with regular tables
SELECT
    s.order_id,
    s.customer_name,
    o.order_date
FROM staging_orders s
JOIN orders o ON o.order_id = s.order_id;

-- No need to DROP - automatic on disconnect
-- But you can drop manually:
DROP TEMPORARY TABLE staging_orders;
```

### Limitations

1. **Cannot be altered**: Once created, you cannot use `ALTER TABLE` on temporary tables
2. **No replication**: Data exists only on the node handling your connection
3. **No snapshots**: Cannot be backed up or restored
4. **Global columnstore not supported**: Global temporary tables must be rowstore
5. **Connection-specific**: Other connections cannot see your temporary tables (except global)

### When to Use Temporary Tables

✅ **Good Use Cases:**
- **ETL staging**: Intermediate data during complex transformations
- **Session-specific calculations**: User-specific aggregations or computations
- **Query optimization**: Breaking complex queries into smaller steps
- **Bulk operations**: Pre-processing data before inserting into permanent tables
- **Testing**: Experimenting without affecting production tables

❌ **Bad Use Cases:**
- Sharing data across connections (use regular tables or global temp tables)
- Long-running processes (data lost on disconnect)
- Data that needs durability or replication
- Very large datasets that exceed memory (use regular columnstore instead)

---

## PROJECTIONS

### What Are Projections?

Projections are **secondary copies** of a table (or subset of columns) with **different sort and shard keys**. They are automatically synchronized with the base table and allow queries to use different access paths for optimal performance.

**Think of projections as:**
- Like materialized views, but automatically updated
- Like secondary indexes, but with full column storage
- Like having multiple physical copies of your table optimized for different queries

### Key Characteristics

#### 1. **Automatic Synchronization**
- Projections are updated **synchronously** in the same transaction as the base table
- Always consistent with the base table (strong consistency)
- No stale data - updates are immediate

#### 2. **Only for Columnstore Tables**
- Projections are **only supported on columnstore tables**
- Not available for rowstore or reference tables

#### 3. **Different Sort and Shard Keys**
- Can have different `SORT KEY` than the base table
- Can have different `SHARD KEY` distribution
- Can include a subset of columns (not all columns required)

#### 4. **Storage Overhead**
- A projection is physically like a second table
- **Doubles storage usage** if all columns are included
- **Doubles write time** (updates both base table and projection)

### Syntax and Examples

#### Basic CREATE PROJECTION Syntax

```sql
CREATE PROJECTION projection_name (
    SHARD KEY (shard_columns),
    SORT KEY (sort_columns)
) AS SELECT columns
FROM base_table;
```

#### Example 1: Optimize Range Queries on Different Columns

**Base Table:**
```sql
CREATE TABLE transactions (
    transaction_id BIGINT,
    customer_id INT,
    transaction_date DATE,
    amount DECIMAL(10,2),
    product_category VARCHAR(50),
    -- Base table sorted by date for time-series queries
    SORT KEY (transaction_date, transaction_id),
    SHARD KEY (customer_id)
);
```

**Projection for Customer Queries:**
```sql
CREATE PROJECTION transactions_by_customer (
    SHARD KEY (customer_id),
    -- Sort by customer for fast customer lookups
    SORT KEY (customer_id, transaction_date)
) AS SELECT
    transaction_id,
    customer_id,
    transaction_date,
    amount
FROM transactions;
```

**Query Performance:**
```sql
-- Fast on BASE TABLE (sorted by date)
SELECT * FROM transactions
WHERE transaction_date BETWEEN '2025-01-01' AND '2025-01-31';

-- Fast on PROJECTION (sorted by customer_id)
SELECT * FROM transactions
WHERE customer_id = 12345
ORDER BY transaction_date;
```

#### Example 2: Optimize ORDER BY/LIMIT Queries

**Base Table:**
```sql
CREATE TABLE orders (
    order_id BIGINT,
    order_date DATE,
    customer_id INT,
    total_amount DECIMAL(12,2),
    status VARCHAR(20),
    SORT KEY (order_date),
    SHARD KEY (customer_id)
);
```

**Projection for Amount-Based Sorting:**
```sql
CREATE PROJECTION orders_by_amount (
    SHARD KEY (customer_id),
    -- Sort by amount to find top orders quickly
    SORT KEY (total_amount DESC, order_id)
) AS SELECT
    order_id,
    order_date,
    customer_id,
    total_amount,
    status
FROM orders;
```

**Query Performance:**
```sql
-- Fast with PROJECTION (pre-sorted by amount)
SELECT * FROM orders
ORDER BY total_amount DESC
LIMIT 10;
```

#### Example 3: Optimize GROUP BY Operations

**Base Table:**
```sql
CREATE TABLE sales (
    sale_id BIGINT,
    sale_date DATE,
    store_id INT,
    product_id INT,
    quantity INT,
    revenue DECIMAL(10,2),
    SORT KEY (sale_date, store_id),
    SHARD KEY (store_id)
);
```

**Projection for Product Analysis:**
```sql
CREATE PROJECTION sales_by_product (
    -- Shard by product to co-locate product data
    SHARD KEY (product_id),
    SORT KEY (product_id, sale_date)
) AS SELECT
    sale_id,
    sale_date,
    product_id,
    quantity,
    revenue
FROM sales;
```

**Query Performance:**
```sql
-- Fast with PROJECTION (data co-located by product_id)
SELECT
    product_id,
    SUM(quantity) AS total_quantity,
    SUM(revenue) AS total_revenue
FROM sales
WHERE product_id IN (100, 200, 300)
GROUP BY product_id;
```

### Using Projections in Queries

#### Automatic Selection (Query Optimizer)
SingleStore's query optimizer automatically chooses the best projection:

```sql
-- Optimizer automatically uses appropriate projection
SELECT * FROM transactions
WHERE customer_id = 12345;
```

#### Manual Hint (Force Specific Projection)
```sql
-- Force use of specific projection
SELECT *
FROM transactions WITH (use_projection='transactions_by_customer')
WHERE customer_id = 12345;
```

### Managing Projections

#### Show Projections
```sql
-- List all projections
SHOW PROJECTIONS;

-- Show details for specific table
SHOW PROJECTIONS ON transactions;

-- Show CREATE statement
SHOW CREATE PROJECTION transactions_by_customer;
```

#### Drop Projections
```sql
DROP PROJECTION transactions_by_customer;
```

#### Check Projection Usage
```sql
-- Check if query used projection
EXPLAIN SELECT * FROM transactions WHERE customer_id = 12345;
-- Look for "PROJECTION: transactions_by_customer" in output
```

### Performance Impact

#### Storage Cost
- **Full projection** (all columns): **2x storage**
- **Partial projection** (subset of columns): **<2x storage**

Example:
```sql
-- Partial projection (only 3 columns)
CREATE PROJECTION transactions_summary (
    SHARD KEY (customer_id),
    SORT KEY (customer_id)
) AS SELECT
    customer_id,
    transaction_date,
    amount  -- Only 3 columns, saves storage
FROM transactions;
```

#### Write Performance
- Projections are updated **synchronously** (same transaction)
- **~2x slower writes** with one projection
- Each additional projection adds overhead

#### Read Performance
- **10-100x faster** for queries matching projection's sort/shard key
- Especially beneficial for:
  - Range scans on different columns
  - ORDER BY/LIMIT on different sort orders
  - GROUP BY on different grouping columns
  - JOIN optimization (co-located joins)

### Projections vs Materialized Views

| Feature | SingleStore Projection | Traditional Materialized View |
|---------|----------------------|------------------------------|
| **Update** | Synchronous (real-time) | Asynchronous (refresh) |
| **Consistency** | Always consistent | May be stale |
| **Storage** | Full copy of columns | Can be aggregated |
| **Use Case** | Different access paths | Pre-computed aggregations |
| **Write Impact** | High (synchronous) | Low (async refresh) |
| **Read Speed** | Very fast | Very fast |

### When to Use Projections

✅ **Good Use Cases:**
- **Multi-dimensional queries**: Need fast access by different columns
- **Different sort orders**: Same data, different ORDER BY patterns
- **Collocated joins**: Join performance on different keys
- **Range queries**: Fast range scans on multiple columns
- **Read-heavy workloads**: Queries far outnumber writes

❌ **Bad Use Cases:**
- **Write-heavy workloads**: Too much synchronous update overhead
- **Low query volume**: Storage cost not justified
- **Aggregated summaries**: Use regular materialized tables instead
- **Rowstore tables**: Projections only work on columnstore

### Best Practices

1. **Start with one projection** - Measure impact before adding more
2. **Include only needed columns** - Reduce storage overhead
3. **Match shard key to query patterns** - Co-locate data for joins/aggregations
4. **Monitor write performance** - Watch for slowdowns on INSERT/UPDATE
5. **Use EXPLAIN** - Verify optimizer uses your projection
6. **Drop unused projections** - Eliminate unnecessary overhead

---

## MATERIALIZED VIEWS

### What Are Materialized Views?

Materialized views are **automatically maintained pre-computed aggregations** that store the results of a query. Unlike regular views (which are just stored SQL), materialized views physically store the aggregate data and are automatically updated when the underlying table changes.

**Think of materialized views as:**
- Pre-computed aggregate summaries
- Similar to traditional materialized views in other databases
- Automatically synchronized with base table (asynchronously)
- Always return up-to-date results (even during background updates)

### Key Characteristics

#### 1. **Asynchronous Background Updates**
- Updates happen in the **same transaction** as the base table
- Maintained **asynchronously in the background** to reduce write overhead
- Queries perform **limited final aggregations** to return current results
- Always **logically consistent** with base table

#### 2. **Only for Columnstore Tables**
- Materialized views are **only supported on permanent columnstore tables**
- Not available for rowstore, temporary, reference, or external tables
- Cannot create materialized views on other views or projections

#### 3. **Aggregation-Focused**
- Designed for **aggregate queries** (SUM, COUNT, AVG)
- **Requires GROUP BY** (at least one column)
- Can include WHERE filters (deterministic expressions only)
- Perfect for data warehouse fact table summarizations

#### 4. **Under the Hood: Uses Projections**
- Materialized views are implemented using projections internally
- When you create a materialized view, SingleStore creates an underlying projection
- Must drop both the view AND the projection when cleaning up

#### 5. **Explicit Query Requirement (Preview Limitation)**
- **Important**: You must explicitly SELECT from the materialized view
- Query optimizer does not automatically rewrite queries yet (coming in future releases)

### Syntax and Examples

#### Basic CREATE MATERIALIZED VIEW Syntax

```sql
CREATE MATERIALIZED VIEW view_name
([SHARD KEY (columns)], [SORT KEY (columns)], [KEY (columns)])
AS
SELECT
    group_column1,
    group_column2,
    SUM(value_column) AS sum_alias,
    COUNT(value_column) AS count_alias,
    AVG(value_column) AS avg_alias
FROM base_table
WHERE filter_conditions  -- Optional
GROUP BY group_column1, group_column2;
```

#### Example 1: Simple Sales Aggregation

```sql
-- Base table
CREATE TABLE sales (
    sale_id BIGINT,
    product_id INT,
    customer_id INT,
    sale_date DATE,
    amount DECIMAL(10,2),
    quantity INT,
    SORT KEY (sale_date),
    SHARD KEY (product_id)
);

-- Materialized view: Daily product sales summary
CREATE MATERIALIZED VIEW daily_product_sales
(SHARD KEY (product_id))
AS
SELECT
    product_id,
    sale_date,
    SUM(amount) AS total_revenue,
    SUM(quantity) AS total_quantity,
    COUNT(*) AS transaction_count,
    AVG(amount) AS avg_sale_amount
FROM sales
GROUP BY product_id, sale_date;

-- Query the materialized view (explicit query required)
SELECT *
FROM daily_product_sales
WHERE product_id = 100
  AND sale_date >= '2025-01-01'
ORDER BY sale_date;
```

#### Example 2: Multi-Dimensional Aggregation with Hierarchy

```sql
-- Transaction fact table
CREATE TABLE transactions (
    transaction_id BIGINT,
    customer_id INT,
    product_category VARCHAR(50),
    region VARCHAR(50),
    transaction_date DATE,
    amount DECIMAL(15,2),
    SORT KEY (transaction_date),
    SHARD KEY (customer_id)
);

-- Materialized view: Category/Region/Month summary
CREATE MATERIALIZED VIEW sales_summary_by_category_region
(SHARD KEY (product_category, region))
AS
SELECT
    product_category,
    region,
    DATE_FORMAT(transaction_date, '%Y-%m') AS year_month,
    SUM(amount) AS total_sales,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(*) AS transaction_count,
    AVG(amount) AS avg_transaction_value
FROM transactions
WHERE amount > 0  -- Filter out returns/adjustments
GROUP BY product_category, region, year_month;

-- Query for specific region and category
SELECT
    year_month,
    total_sales,
    unique_customers,
    avg_transaction_value
FROM sales_summary_by_category_region
WHERE product_category = 'Electronics'
  AND region = 'North America'
ORDER BY year_month DESC;
```

#### Example 3: Using Expressions and Aggregations

```sql
-- Order lines table
CREATE TABLE order_lines (
    order_id BIGINT,
    line_number INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    discount_pct DECIMAL(5,2),
    order_date DATE,
    SORT KEY (order_date),
    SHARD KEY (order_id)
);

-- Materialized view: Daily order metrics with calculated fields
CREATE MATERIALIZED VIEW daily_order_metrics
(SHARD KEY (order_date))
AS
SELECT
    order_date,
    COUNT(DISTINCT order_id) AS order_count,
    SUM(quantity * unit_price * (1 - discount_pct/100)) AS net_revenue,
    SUM(quantity * unit_price) AS gross_revenue,
    SUM(quantity * unit_price * discount_pct/100) AS total_discounts,
    AVG(quantity * unit_price * (1 - discount_pct/100)) AS avg_line_value
FROM order_lines
GROUP BY order_date;

-- Query recent performance
SELECT *
FROM daily_order_metrics
WHERE order_date >= CURDATE() - INTERVAL 30 DAY
ORDER BY order_date DESC;
```

#### Example 4: Rolling Window Aggregation

```sql
-- Events table for time-series data
CREATE TABLE events (
    event_id BIGINT,
    device_id INT,
    event_time DATETIME(6),
    value DECIMAL(18,2),
    SORT KEY (event_time),
    SHARD KEY (device_id)
);

-- Materialized view: 5-minute rolling windows
CREATE MATERIALIZED VIEW events_5min_window
(SHARD KEY (device_id))
AS
SELECT
    device_id,
    TIME_BUCKET('5m', event_time) AS time_bucket,
    SUM(value) AS sum_value,
    AVG(value) AS avg_value,
    COUNT(*) AS event_count
FROM events
GROUP BY device_id, time_bucket;

-- Query recent 5-minute aggregates
SELECT *
FROM events_5min_window
WHERE device_id = 12345
  AND time_bucket >= NOW() - INTERVAL 1 HOUR
ORDER BY time_bucket DESC;
```

### Managing Materialized Views

#### Show Materialized Views
```sql
-- Use SHOW CREATE VIEW (same as regular views)
SHOW CREATE VIEW daily_product_sales;

-- Shows the underlying projection structure
```

#### Drop Materialized Views
```sql
-- IMPORTANT: Must drop BOTH the view AND the underlying projection

-- Step 1: Drop the view
DROP VIEW daily_product_sales;

-- Step 2: Drop the underlying projection (same name as view)
DROP PROJECTION daily_product_sales ON sales;
```

#### Check View Definition
```sql
-- See the full CREATE statement
SHOW CREATE VIEW sales_summary_by_category_region;
```

### Important Limitations and Requirements

#### Requirements
1. **GROUP BY mandatory**: At least one GROUP BY column required
2. **Supported aggregates**: Only SUM, COUNT, AVG (more coming)
3. **Permanent tables only**: No temp tables, reference tables, external tables, or other views
4. **Two-phase commit**: Must be enabled (default)
5. **Column names**: Aggregate columns cannot have same name as base table columns
6. **Explicit queries**: Must query the materialized view directly (no automatic query rewriting yet)

#### Restrictions
1. **No projections on materialized views**: Cannot create projections on top of materialized views
2. **No indexes**: Indexes not supported on materialized views
3. **Base table restrictions**:
   - Cannot TRUNCATE or RENAME base table
   - Cannot ALTER columns used in materialized view
4. **Must drop all views first**: All materialized views must be dropped before dropping base table
5. **Read-only**: Cannot INSERT, UPDATE, or DELETE on materialized views

#### Permissions
- SELECT permission: Same as base table
- CREATE MATERIALIZED VIEW: Same as CREATE VIEW permission
- UPDATE/INSERT/DELETE: Not allowed

### Performance Impact

#### Storage Cost
- **Full aggregated data**: Stores pre-computed aggregates
- **Additional projection storage**: Underlying projection adds overhead
- **Less than full projections**: Only stores grouped + aggregated data

#### Write Performance
- **Lower overhead than projections**: Asynchronous background updates
- **Same transaction**: Logically consistent but updated in background
- **Reduced write latency**: Minimal impact on INSERT/UPDATE transactions

#### Read Performance
- **100-1000x faster**: For complex aggregations over large datasets
- **Constant time lookups**: Pre-computed results
- **Limited final aggregation**: Small amount of work at query time for consistency
- **Best for**: Repeated aggregate queries on large fact tables

### Materialized Views vs Projections

| Feature | Materialized Views | Projections |
|---------|-------------------|-------------|
| **Purpose** | Pre-computed aggregations | Different access paths |
| **Data Stored** | Grouped + aggregated | Full column copies |
| **Update Mode** | Asynchronous (background) | Synchronous (same txn) |
| **Write Overhead** | Low | High |
| **Best For** | Aggregate queries | Multi-dimensional access |
| **GROUP BY** | Required | Not applicable |
| **Aggregations** | SUM, COUNT, AVG | Not applicable |
| **Storage** | Smaller (aggregated) | Larger (full copy) |
| **Use Case** | Dashboards, reports | Query optimization |

### When to Use Materialized Views

✅ **Perfect Use Cases:**
- **Aggregate dashboards**: Pre-computed KPIs and metrics
- **Data warehouse reporting**: Summarizations of fact tables
- **Time-series rollups**: Hourly/daily aggregations over large datasets
- **Multi-dimensional analysis**: GROUP BY multiple dimensions
- **Repeated aggregate queries**: Same aggregations run frequently
- **Large dataset aggregations**: SUM/COUNT/AVG over billions of rows

❌ **Not Suitable For:**
- **Detail-level queries**: Use projections or base table instead
- **Non-aggregate queries**: Materialized views require aggregations
- **Frequently changing aggregation logic**: Requires drop/recreate
- **Real-time write-heavy workloads**: Better to aggregate at query time
- **Simple queries**: Overhead not justified for trivial aggregations

### Best Practices

1. **Design for repeated queries** - Only create materialized views for frequently-run aggregate queries
2. **Include necessary dimensions** - GROUP BY all dimensions needed for filtering/slicing
3. **Use SHARD KEY wisely** - Shard by most commonly filtered dimension
4. **Choose appropriate granularity** - Balance between detail and aggregation (e.g., hourly vs daily)
5. **Monitor update performance** - Watch background update lag during heavy write periods
6. **Explicitly query the view** - Remember to SELECT from the materialized view directly
7. **Drop both view and projection** - Always clean up both objects when removing
8. **Test aggregation logic** - Verify results match base table queries before production use

### Practical Pattern: Hierarchical Materialized Views

```sql
-- Base fact table
CREATE TABLE sales_transactions (
    transaction_id BIGINT,
    product_id INT,
    customer_id INT,
    store_id INT,
    region_id INT,
    transaction_timestamp DATETIME(6),
    amount DECIMAL(15,2),
    quantity INT,
    SORT KEY (transaction_timestamp),
    SHARD KEY (store_id)
);

-- Level 1: Hourly rollup by store/product
CREATE MATERIALIZED VIEW sales_hourly
(SHARD KEY (store_id, product_id))
AS
SELECT
    store_id,
    product_id,
    TIME_BUCKET('1h', transaction_timestamp) AS hour_bucket,
    SUM(amount) AS total_sales,
    SUM(quantity) AS total_quantity,
    COUNT(*) AS transaction_count
FROM sales_transactions
GROUP BY store_id, product_id, hour_bucket;

-- Level 2: Daily rollup by store
CREATE MATERIALIZED VIEW sales_daily_by_store
(SHARD KEY (store_id))
AS
SELECT
    store_id,
    DATE(transaction_timestamp) AS sale_date,
    SUM(amount) AS total_sales,
    SUM(quantity) AS total_quantity,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(*) AS transaction_count
FROM sales_transactions
GROUP BY store_id, sale_date;

-- Level 3: Daily rollup by region
CREATE MATERIALIZED VIEW sales_daily_by_region
(SHARD KEY (region_id))
AS
SELECT
    region_id,
    DATE(transaction_timestamp) AS sale_date,
    SUM(amount) AS total_sales,
    COUNT(DISTINCT store_id) AS active_stores,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM sales_transactions
GROUP BY region_id, sale_date;

-- Query each level as needed
-- Hourly detail for specific store/product
SELECT * FROM sales_hourly
WHERE store_id = 100 AND product_id = 5000
  AND hour_bucket >= '2025-01-01'
ORDER BY hour_bucket;

-- Daily store performance
SELECT * FROM sales_daily_by_store
WHERE store_id = 100
  AND sale_date >= CURDATE() - INTERVAL 30 DAY
ORDER BY sale_date;

-- Regional trends
SELECT * FROM sales_daily_by_region
WHERE region_id = 5
ORDER BY sale_date DESC
LIMIT 90;
```

---

## COMPARISON

### All Three Features Compared

| Feature | Temporary Tables | Projections | Materialized Views |
|---------|-----------------|-------------|-------------------|
| **Purpose** | Session-scoped staging | Query performance optimization | Pre-computed aggregations |
| **Lifetime** | Connection duration | Permanent | Permanent |
| **Visibility** | Single session | All sessions | All sessions |
| **Data Type** | Any | Full column copies | Aggregated results |
| **Storage** | Memory/disk | Disk (columnstore) | Disk (columnstore) |
| **Sync with base** | N/A (independent) | Synchronous | Asynchronous |
| **Replication** | No | Yes | Yes |
| **Durability** | No | Yes | Yes |
| **Write Overhead** | None on base table | High (synchronous) | Low (async background) |
| **Read Performance** | N/A | 10-100x for matching queries | 100-1000x for aggregates |
| **Requirements** | None | Columnstore table | Columnstore + GROUP BY |
| **Use Case** | ETL, staging | Multi-dimensional access | Dashboards, reports |
| **Best For** | Temporary data | Same data, different keys | SUM/COUNT/AVG queries |
| **Overhead** | None on base | 2x storage + writes | Aggregated storage + async |

### Decision Matrix: When to Use Each Feature

**Use Temporary Tables when:**
- ✅ Need session-specific data
- ✅ Performing multi-step ETL transformations
- ✅ Testing queries without affecting production
- ✅ Data doesn't need to persist beyond session
- ✅ Breaking down complex operations into steps

**Use Projections when:**
- ✅ Need fast access by different sort/shard keys
- ✅ Same detail data, different query patterns
- ✅ Read-heavy workload (queries >> writes)
- ✅ Multi-dimensional detail queries
- ✅ Storage and write overhead are acceptable
- ❌ Avoid for write-heavy workloads

**Use Materialized Views when:**
- ✅ Running same aggregate queries repeatedly
- ✅ Dashboard/reporting with SUM/COUNT/AVG
- ✅ Large fact table summarizations
- ✅ Time-series rollups (hourly/daily aggregations)
- ✅ Multi-dimensional OLAP cubes
- ❌ Avoid for detail-level queries

### Combining All Three Features

**Optimal Pattern:**
1. **Temporary Tables**: For ETL staging and intermediate calculations
2. **Projections**: On detail tables for multi-dimensional access
3. **Materialized Views**: On fact tables for aggregate reporting

**Example Workflow:**
```sql
-- 1. Load raw data into temporary staging table
CREATE TEMPORARY TABLE staging_sales (...);
INSERT INTO staging_sales SELECT ... FROM source;

-- 2. Clean and transform, then load into production table
INSERT INTO sales_fact
SELECT * FROM staging_sales WHERE valid = 1;

-- 3. Production table has projection for different access patterns
CREATE PROJECTION sales_by_customer (...)
AS SELECT ... FROM sales_fact;

-- 4. Materialized view provides pre-aggregated dashboard metrics
CREATE MATERIALIZED VIEW daily_sales_summary
AS SELECT date, SUM(amount), COUNT(*)
FROM sales_fact
GROUP BY date;
```

---

## PRACTICAL EXAMPLES

### Example 1: ETL with Temporary Table

```sql
-- Step 1: Create temporary staging table
CREATE TEMPORARY TABLE staging_customer_orders (
    customer_id INT,
    order_count INT,
    total_spent DECIMAL(15,2),
    avg_order_value DECIMAL(10,2),
    SHARD KEY (customer_id)
);

-- Step 2: Populate with complex aggregation
INSERT INTO staging_customer_orders
SELECT
    customer_id,
    COUNT(*) AS order_count,
    SUM(total_amount) AS total_spent,
    AVG(total_amount) AS avg_order_value
FROM orders
WHERE order_date >= '2024-01-01'
GROUP BY customer_id;

-- Step 3: Enrich with additional data
UPDATE staging_customer_orders s
JOIN customers c ON c.customer_id = s.customer_id
SET s.customer_name = c.name;

-- Step 4: Load into final table
INSERT INTO customer_summary
SELECT * FROM staging_customer_orders
WHERE total_spent > 1000;

-- Step 5: Temporary table automatically dropped on disconnect
```

### Example 2: Query Optimization with Projection

```sql
-- Base table for transaction data
CREATE TABLE financial_transactions (
    transaction_id BIGINT,
    account_id INT,
    transaction_date DATE,
    amount DECIMAL(15,2),
    transaction_type VARCHAR(20),
    description TEXT,
    -- Sorted by date for time-series queries
    SORT KEY (transaction_date, transaction_id),
    SHARD KEY (account_id)
);

-- Projection 1: Optimize account-based queries
CREATE PROJECTION transactions_by_account (
    SHARD KEY (account_id),
    SORT KEY (account_id, transaction_date)
) AS SELECT
    transaction_id,
    account_id,
    transaction_date,
    amount,
    transaction_type
FROM financial_transactions;

-- Projection 2: Optimize amount-based reporting
CREATE PROJECTION transactions_by_amount (
    SHARD KEY (account_id),
    SORT KEY (amount DESC, transaction_date)
) AS SELECT
    transaction_id,
    account_id,
    transaction_date,
    amount,
    transaction_type
FROM financial_transactions;

-- Query 1: Fast on base table (sorted by date)
SELECT * FROM financial_transactions
WHERE transaction_date BETWEEN '2025-01-01' AND '2025-12-31'
ORDER BY transaction_date;

-- Query 2: Fast on transactions_by_account projection
SELECT
    account_id,
    SUM(amount) AS total_amount
FROM financial_transactions
WHERE account_id = 12345
GROUP BY account_id;

-- Query 3: Fast on transactions_by_amount projection
SELECT * FROM financial_transactions
ORDER BY amount DESC
LIMIT 100;
```

### Example 3: Combining Temporary Tables and Projections

```sql
-- Base table with projection for performance
CREATE TABLE sales_data (
    sale_id BIGINT,
    sale_date DATE,
    product_id INT,
    customer_id INT,
    revenue DECIMAL(12,2),
    SORT KEY (sale_date),
    SHARD KEY (product_id)
);

-- Projection for customer analysis
CREATE PROJECTION sales_by_customer (
    SHARD KEY (customer_id),
    SORT KEY (customer_id, sale_date)
) AS SELECT
    sale_id,
    sale_date,
    customer_id,
    product_id,
    revenue
FROM sales_data;

-- Use temporary table for complex multi-step analysis
CREATE TEMPORARY TABLE customer_segments (
    customer_id INT,
    segment VARCHAR(20),
    total_revenue DECIMAL(15,2),
    SHARD KEY (customer_id)
);

-- Step 1: Aggregate using projection (fast customer grouping)
INSERT INTO customer_segments
SELECT
    customer_id,
    CASE
        WHEN SUM(revenue) > 100000 THEN 'VIP'
        WHEN SUM(revenue) > 10000 THEN 'Premium'
        ELSE 'Standard'
    END AS segment,
    SUM(revenue) AS total_revenue
FROM sales_data  -- Uses sales_by_customer projection automatically
WHERE sale_date >= '2024-01-01'
GROUP BY customer_id;

-- Step 2: Further analysis on temporary table
SELECT
    segment,
    COUNT(*) AS customer_count,
    AVG(total_revenue) AS avg_revenue,
    SUM(total_revenue) AS segment_revenue
FROM customer_segments
GROUP BY segment
ORDER BY segment_revenue DESC;

-- Temporary table dropped on disconnect
```

### Example 4: Global Temporary Table for Cross-Session Coordination

```sql
-- Create global temporary table for job coordination
CREATE ROWSTORE GLOBAL TEMPORARY TABLE job_queue (
    job_id INT AUTO_INCREMENT,
    job_type VARCHAR(50),
    status VARCHAR(20) DEFAULT 'pending',
    created_at DATETIME DEFAULT NOW(),
    processed_by VARCHAR(100),
    PRIMARY KEY (job_id),
    SHARD KEY (job_id)
);

-- Session 1: Add jobs
INSERT INTO job_queue (job_type) VALUES ('report_generation');
INSERT INTO job_queue (job_type) VALUES ('data_cleanup');

-- Session 2: Pick up jobs
UPDATE job_queue
SET status = 'processing', processed_by = CONNECTION_ID()
WHERE status = 'pending'
LIMIT 1;

-- Must drop manually when done
DROP TABLE job_queue;
```

---

## Summary

### TEMPORARY TABLES
- **Purpose**: Session-scoped staging and intermediate calculations
- **Lifetime**: Connection duration (automatic cleanup)
- **Best for**: ETL, testing, session-specific data
- **Cost**: No overhead on base tables

### PROJECTIONS
- **Purpose**: Performance optimization with alternative access paths
- **Lifetime**: Permanent (until explicitly dropped)
- **Best for**: Multi-dimensional queries, different sort orders
- **Cost**: 2x storage + slower writes (synchronous updates)

### MATERIALIZED VIEWS (NEW!)
- **Purpose**: Pre-computed aggregate results
- **Lifetime**: Permanent (until explicitly dropped)
- **Best for**: Dashboards, reports, aggregate queries (SUM/COUNT/AVG)
- **Cost**: Aggregated storage + low async write overhead

### When to Use Each

**Use Temporary Tables when:**
- You need session-specific data
- Performing multi-step ETL transformations
- Testing queries without affecting production
- Data doesn't need to persist beyond session

**Use Projections when:**
- Queries need different sort/shard keys for performance
- Read performance is critical (read-heavy workload)
- Multiple query patterns on same data
- Storage and write overhead are acceptable trade-offs

**Use Materialized Views when:**
- Running same aggregate queries repeatedly
- Building dashboards with pre-computed KPIs
- Summarizing large fact tables
- Need 100-1000x faster aggregate query performance

**Use All Three Together:**
1. **Temporary tables** for ETL staging and intermediate calculations
2. **Projections** on detail tables for multi-dimensional access
3. **Materialized views** for pre-computed aggregate reporting
- Example: Staging → Temp tables → Production tables with projections → Materialized views for dashboards
