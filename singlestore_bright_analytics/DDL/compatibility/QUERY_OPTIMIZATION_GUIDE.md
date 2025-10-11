# SingleStore Query Optimization Quick Reference

## Table Distribution Summary

| Storage Type | Table Count | Primary Use Case | Key Feature |
|--------------|-------------|------------------|-------------|
| **COLUMNSTORE** | 88 | Analytics, aggregations, time-series | Sort keys for segment elimination |
| **ROWSTORE** | 289 | Transactional, point lookups, updates | Fast indexed lookups |

## Shard Key Patterns

| Pattern | Table Count | Example | Purpose |
|---------|-------------|---------|---------|
| `dossier_id` | 88 | `accounts`, `transaction_lines` | Multi-tenant isolation |
| `company_id` | 12 | `conso_company_periods` | Company-level isolation |
| `date` | 35 | `transaction_lines_c*` | Time-series distribution |
| `id` | 242 | `users`, `countries`, `currencies` | General distribution |

## Query Optimization Patterns

### 1. Tenant-Specific Queries (Single Partition) ⚡ FASTEST

```sql
-- ✅ OPTIMAL: Hits single partition
SELECT * FROM accounts
WHERE dossier_id = 123 AND extref = 'CUST001';

-- ✅ OPTIMAL: All tenant data co-located
SELECT a.*, t.amount
FROM accounts a
JOIN transaction_lines t ON a.id = t.account_id
WHERE a.dossier_id = 123 AND t.dossier_id = 123;

-- ❌ AVOID: Multi-partition scan
SELECT * FROM accounts WHERE extref = 'CUST001';
-- Missing dossier_id in WHERE clause

-- ❌ AVOID: Cross-tenant query (unless necessary)
SELECT COUNT(*) FROM accounts;
-- Scans all partitions
```

**Performance:** 10-100x faster with tenant filter

### 2. Time-Series Queries (Segment Elimination) ⚡⚡ VERY FAST

```sql
-- ✅ OPTIMAL: Segment elimination on sort key
SELECT date, SUM(amount)
FROM transaction_lines_c1
WHERE date BETWEEN '2024-01-01' AND '2024-01-31'
GROUP BY date;
-- Scans only January segments

-- ✅ OPTIMAL: Combines partition pruning + segment elimination
SELECT SUM(ds_17_amount)
FROM transaction_lines_c1
WHERE dossiers_3_id = 123
  AND date >= '2024-01-01';
-- Single partition + minimal segments

-- ❌ AVOID: No filter on sort key
SELECT SUM(amount)
FROM transaction_lines_c1
WHERE countries_1_id = 5;
-- Full table scan across all segments
```

**Performance:** 10-100x faster with date filter on COLUMNSTORE

### 3. Analytical Queries (COLUMNSTORE Optimized) ⚡⚡

```sql
-- ✅ OPTIMAL: Column projection + aggregation
SELECT
  date,
  SUM(amount) as total_amount,
  AVG(amount) as avg_amount,
  COUNT(*) as transaction_count
FROM budget_lines
WHERE date >= '2024-01-01'
GROUP BY date
ORDER BY date;
-- Leverages columnar format + sort key

-- ✅ OPTIMAL: Filtered aggregation with segment elimination
SELECT dossier_id, SUM(amount)
FROM aging_lines
WHERE created_at >= '2024-01-01'
GROUP BY dossier_id;

-- ❌ AVOID: SELECT * on COLUMNSTORE
SELECT * FROM transaction_lines_c1;
-- Reads all columns (less efficient)

-- ❌ AVOID: Non-grouped aggregation without filter
SELECT AVG(amount) FROM budget_lines;
-- Scans entire table
```

**Performance:** 5-50x faster with proper filtering

### 4. Transactional Queries (ROWSTORE Optimized) ⚡

```sql
-- ✅ OPTIMAL: Primary key lookup
SELECT * FROM accounts
WHERE dossier_id = 123 AND id = 456;
-- Index seek on composite PK

-- ✅ OPTIMAL: Indexed foreign key lookup
SELECT * FROM gl_accounts
WHERE dossier_id = 123 AND extref = 'ACC001';
-- Uses unique key index

-- ✅ OPTIMAL: Small batch insert
INSERT INTO accounts (dossier_id, name, extref) VALUES
  (123, 'Customer A', 'CUST001'),
  (123, 'Customer B', 'CUST002'),
  (123, 'Customer C', 'CUST003');
-- Single statement, same partition

-- ❌ AVOID: Full table scan on ROWSTORE
SELECT * FROM accounts WHERE name LIKE '%test%';
-- Consider full-text index if needed
```

**Performance:** Sub-millisecond point lookups

### 5. Join Optimization (Co-location) ⚡⚡

```sql
-- ✅ OPTIMAL: Co-located join (same shard key)
SELECT
  a.name,
  SUM(t.amount) as total
FROM accounts a
JOIN transaction_lines t ON a.id = t.account_id
WHERE a.dossier_id = 123 AND t.dossier_id = 123
GROUP BY a.name;
-- Both tables sharded on dossier_id, join on same partition

-- ✅ GOOD: Small dimension table broadcast
SELECT a.*, c.name as country_name
FROM accounts a
JOIN countries c ON a.country_code = c.code
WHERE a.dossier_id = 123;
-- countries is small reference table

-- ⚠️ CAUTION: Cross-partition join
SELECT a.*, t.*
FROM accounts a
JOIN transaction_lines t ON a.id = t.account_id;
-- Without dossier_id filter, joins across all partitions

-- ❌ AVOID: Join without shard key filter
SELECT COUNT(*)
FROM accounts a
JOIN transaction_lines t ON a.extref = t.account_extref;
-- Cartesian join across partitions
```

**Performance:** 5-20x faster with co-located joins

## Query Patterns by Table Type

### Compressed Tables (`transaction_lines_c1` - `c48`)

**Schema:**
```sql
PRIMARY KEY (id, date)
SHARD KEY (date)
SORT KEY (date)
COLUMNSTORE
```

**Optimal Query:**
```sql
SELECT
  date,
  dossiers_3_id,
  SUM(ds_17_amount) as total
FROM transaction_lines_c1
WHERE date BETWEEN '2024-01-01' AND '2024-12-31'  -- Shard key filter
  AND dossiers_3_id = 123                          -- Tenant filter
GROUP BY date, dossiers_3_id
ORDER BY date;
```

**Why it's fast:**
- ✅ Date filter → partition pruning
- ✅ Date in sort key → segment elimination
- ✅ COLUMNSTORE → columnar aggregation
- ✅ Column projection → minimal I/O

### Fact Tables (`*_lines`)

**Schema Example (`budget_lines`):**
```sql
PRIMARY KEY (id)
SHARD KEY (id)
SORT KEY (id, date)
COLUMNSTORE
```

**Optimal Query:**
```sql
SELECT
  date,
  SUM(amount) as total_amount,
  SUM(value1) as total_value1
FROM budget_lines
WHERE budget_item_id IN (SELECT id FROM budget_items WHERE dossier_id = 123)
  AND date >= '2024-01-01'
GROUP BY date
ORDER BY date;
```

**Why it's fast:**
- ✅ Subquery filters to single tenant
- ✅ Date filter enables segment elimination
- ✅ GROUP BY on sort key
- ✅ Column aggregation

### Dimension Tables (`accounts`, `companies`)

**Schema Example (`accounts`):**
```sql
PRIMARY KEY (dossier_id, id)
SHARD KEY (dossier_id)
ROWSTORE
```

**Optimal Query:**
```sql
-- Single account lookup
SELECT * FROM accounts
WHERE dossier_id = 123 AND id = 456;

-- Tenant's accounts
SELECT id, name, vat_number
FROM accounts
WHERE dossier_id = 123
  AND is_customer = 1
ORDER BY name;

-- With join
SELECT a.name, COUNT(t.id) as transaction_count
FROM accounts a
LEFT JOIN transaction_lines t ON a.id = t.account_id AND a.dossier_id = t.dossier_id
WHERE a.dossier_id = 123
GROUP BY a.id, a.name;
```

**Why it's fast:**
- ✅ All queries filtered by dossier_id (single partition)
- ✅ Primary key includes shard key
- ✅ ROWSTORE optimized for point lookups
- ✅ Join co-located on same partition

## Anti-Patterns to Avoid

### ❌ 1. Missing Shard Key Filter

```sql
-- BAD: Scans all partitions
SELECT * FROM accounts WHERE name = 'ACME Corp';

-- GOOD: Single partition
SELECT * FROM accounts WHERE dossier_id = 123 AND name = 'ACME Corp';
```

### ❌ 2. Forgetting Foreign Key Constraint in Application

```sql
-- BAD: Foreign keys not enforced
DELETE FROM dossiers WHERE id = 123;
-- Orphans remain in accounts, transaction_lines, etc.

-- GOOD: Manual cascade
BEGIN;
DELETE FROM transaction_lines WHERE dossier_id = 123;
DELETE FROM accounts WHERE dossier_id = 123;
DELETE FROM dossiers WHERE id = 123;
COMMIT;
```

### ❌ 3. Individual Inserts in Loop

```sql
-- BAD: 1000 round trips
FOR EACH customer IN customers:
  INSERT INTO accounts (dossier_id, name) VALUES (123, customer.name);

-- GOOD: Batch insert
INSERT INTO accounts (dossier_id, name) VALUES
  (123, 'Customer 1'),
  (123, 'Customer 2'),
  ...
  (123, 'Customer 1000');
```

### ❌ 4. Selecting All Columns from COLUMNSTORE

```sql
-- BAD: Reads all columns
SELECT * FROM transaction_lines_c1 WHERE date >= '2024-01-01';

-- GOOD: Project needed columns
SELECT date, dossiers_3_id, ds_17_amount
FROM transaction_lines_c1
WHERE date >= '2024-01-01';
```

### ❌ 5. Using id for Ordering

```sql
-- BAD: AUTO_INCREMENT may have gaps
SELECT * FROM accounts ORDER BY id LIMIT 10;
-- May skip recent records

-- GOOD: Use timestamp
SELECT * FROM accounts ORDER BY created_at DESC LIMIT 10;
```

## Index Usage

### When Indexes Are Used

```sql
-- ✅ Primary key lookup
WHERE dossier_id = 123 AND id = 456

-- ✅ Unique key lookup
WHERE dossier_id = 123 AND extref = 'CUST001'

-- ✅ Indexed column filter
WHERE data_source_id = 789

-- ✅ Composite index prefix
WHERE dossier_id = 123 AND created_at >= '2024-01-01'
-- Uses index on (dossier_id, created_at)
```

### When Indexes Are NOT Used

```sql
-- ❌ Function on indexed column
WHERE YEAR(created_at) = 2024

-- ❌ Non-prefix of composite index
WHERE created_at >= '2024-01-01'
-- Index on (dossier_id, created_at) not fully used

-- ❌ OR condition across different columns
WHERE dossier_id = 123 OR company_id = 456

-- ❌ Like with leading wildcard
WHERE name LIKE '%Corp%'
```

## Monitoring Queries

### Check Query Performance

```sql
-- Recent queries
SELECT
  query_text,
  run_time_ms,
  rows_affected,
  start_time
FROM information_schema.mv_query_activities
WHERE database_name = 'brana2_7bfdf39c'
ORDER BY start_time DESC
LIMIT 20;

-- Slow queries
SELECT
  query_text,
  run_time_ms,
  rows_affected
FROM information_schema.mv_query_activities
WHERE database_name = 'brana2_7bfdf39c'
  AND run_time_ms > 1000
ORDER BY run_time_ms DESC
LIMIT 20;
```

### Check Table Statistics

```sql
-- Table sizes
SELECT
  table_name,
  table_rows,
  ROUND((data_length + index_length) / 1024 / 1024, 2) as size_mb
FROM information_schema.tables
WHERE table_schema = 'brana2_7bfdf39c'
ORDER BY (data_length + index_length) DESC
LIMIT 20;

-- Columnstore segment statistics
SELECT
  table_name,
  SUM(rows) as total_rows,
  COUNT(*) as segment_count,
  AVG(rows) as avg_rows_per_segment
FROM information_schema.mv_table_statistics
WHERE database_name = 'brana2_7bfdf39c'
GROUP BY table_name
HAVING segment_count > 0
ORDER BY total_rows DESC;
```

### Check Partition Distribution

```sql
-- Data distribution across partitions
SELECT
  partition_ordinal,
  COUNT(*) as table_count,
  SUM(table_rows) as total_rows
FROM information_schema.partitions
WHERE table_schema = 'brana2_7bfdf39c'
GROUP BY partition_ordinal
ORDER BY partition_ordinal;
```

## Quick Wins Checklist

- [ ] Always include `dossier_id` in WHERE clause for tenant queries
- [ ] Use date filters on time-series tables
- [ ] Project specific columns (not SELECT *) on COLUMNSTORE
- [ ] Batch inserts (1000-5000 rows)
- [ ] Include shard key in JOIN conditions
- [ ] Use EXPLAIN to verify partition pruning
- [ ] Monitor slow query log
- [ ] Create indexes on frequently filtered columns
- [ ] Use prepared statements for repeated queries
- [ ] Handle foreign key cascades in application code

## Performance Expectations

| Query Type | Expected Latency | Throughput |
|------------|------------------|------------|
| PK lookup (ROWSTORE) | < 1ms | 100,000+ QPS |
| Tenant-filtered select | < 10ms | 50,000+ QPS |
| Time-range aggregate (COLUMNSTORE) | 10-100ms | 10,000+ QPS |
| Complex analytical query | 100ms-1s | 1,000+ QPS |
| Full table scan | 1s-10s | Avoid in production |

## Getting Help

1. **Explain Plan:** `EXPLAIN <query>`
2. **Profile Query:** `PROFILE <query>`
3. **Visual Explain:** SingleStore Studio
4. **Documentation:** https://docs.singlestore.com/
5. **Forums:** https://www.singlestore.com/forum/

---

**For detailed table-by-table analysis, see:** `VALIDATION_REPORT.md`
**For comprehensive review:** `REVIEW_SUMMARY.md`
**For deployment guide:** `README.md`
