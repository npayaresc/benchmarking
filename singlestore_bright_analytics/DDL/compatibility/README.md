# BrightAnalytics MySQL to SingleStore Schema Migration

## Overview

This directory contains the **compatibility version** of the BrightAnalytics schema migrated from MySQL to SingleStore. The migration prioritizes maximum compatibility while taking advantage of SingleStore's distributed architecture.

## Migration Summary

**Source:** `mysql_bright_analytics/DDL/` (378 SQL files)
**Target:** `singlestore_bright_analytics/DDL/compatibility/`

### Conversion Statistics

- **Total Files:** 378
- **Successfully Converted:** 378
- **Errors:** 0
- **Partitions Converted:** 35
- **Foreign Keys Marked:** 672
- **COLUMNSTORE Tables:** 88 (analytical/aggregated tables)
- **ROWSTORE Tables:** 290 (dimension/transactional tables)

## Key Changes

### 1. Storage Engine Selection

Tables are automatically assigned the appropriate storage engine based on their usage pattern:

#### COLUMNSTORE Tables (88 tables)
Used for analytical queries and aggregated data:
- Compressed tables (e.g., `transaction_lines_c1`, `aging_lines_c10`)
- Fact tables ending in `_lines` (e.g., `budget_lines`, `cash_lines`)
- Aggregation tables (`actuals`, `metrics`, `history`, `statistics`)

**Benefits:**
- Columnar compression for storage efficiency
- Optimized for analytical queries with aggregations
- Better performance for reporting workloads

#### ROWSTORE Tables (290 tables)
Used for transactional queries and dimension data:
- Dimension tables (`accounts`, `companies`, `users`)
- Reference data (`types`, `statuses`, `categories`, `groups`)
- Configuration tables

**Benefits:**
- Row-oriented storage for OLTP workloads
- Optimized for point lookups and inserts
- Lower latency for transactional operations

### 2. Partitioning → Shard Keys

MySQL range partitioning has been converted to SingleStore shard keys for distributed performance:

**Original (MySQL):**
```sql
PARTITION BY RANGE (year(`date`))
(PARTITION p2020 VALUES LESS THAN (2021) ENGINE = InnoDB,
 PARTITION p2021 VALUES LESS THAN (2022) ENGINE = InnoDB,
 ...
 PARTITION p9999 VALUES LESS THAN MAXVALUE ENGINE = InnoDB)
```

**Converted (SingleStore):**
```sql
SHARD KEY (`date`) /* Added for distributed performance */
```

**Shard Key Selection Strategy:**
1. Use original partition key if table was partitioned (35 tables)
2. Use `dossier_id` if present (primary tenant identifier)
3. Use `company_id` if present
4. Use `customer_id` if present
5. Fall back to `id` (primary key)

### 3. Foreign Key Constraints

SingleStore does not enforce foreign key constraints in distributed mode. All foreign keys are preserved as **reference-only** metadata:

**Example:**
```sql
/* Reference only - not enforced */ CONSTRAINT `accounts_dossier_id_foreign`
  FOREIGN KEY (`dossier_id`) REFERENCES `dossiers` (`id`) ON DELETE CASCADE
```

**Important:** Application logic must maintain referential integrity.

### 4. AUTO_INCREMENT Handling

SingleStore handles AUTO_INCREMENT differently in distributed mode. Original values are preserved as comments:

```sql
/* AUTO_INCREMENT=56243471 - SingleStore handles this in distributed mode */
```

### 5. Character Set Normalization

- `utf8mb3` → `utf8`
- `utf8mb4` → preserved as-is
- MySQL-specific ENCRYPTION directives removed

### 6. MySQL-Specific Syntax Removed

- Version-specific comments (`/*!40xxx */`, `/*!50xxx */`) stripped
- MySQL-specific settings removed
- Engine directives converted to SingleStore equivalents

## File Organization

Each converted file includes a migration header:

```sql
-- SingleStore DDL Migration (Compatibility Version)
-- Source: [original_filename]
-- Migrated from MySQL to SingleStore
--
-- Notes:
--   - Foreign keys are reference-only (not enforced)
--   - Storage engine chosen based on table usage pattern
--   - Shard keys added for distributed performance
--   - Original partitioning converted to shard keys
```

## Notable Migrated Tables

### Core Transactional Tables
- `transaction_lines` (56.2M+ rows) - ROWSTORE
- `transaction_lines_c1` through `transaction_lines_c48` - COLUMNSTORE with date shard keys
- `accounts` (49K+ rows) - ROWSTORE with dossier_id shard key
- `companies` - ROWSTORE with id shard key

### Analytical/Aggregated Tables
- `budget_lines` (35K+ rows) - COLUMNSTORE
- `aging_lines` - COLUMNSTORE
- `cash_lines` - COLUMNSTORE
- Various `*_lines_c*` compression tables - COLUMNSTORE

### Dimension Tables
- `dossiers` - ROWSTORE
- `users` - ROWSTORE
- `data_sources` - ROWSTORE
- `gl_accounts` - ROWSTORE

## Deployment Instructions

### 1. Create Database

```bash
mysql -h <singlestore-host> -u <user> -p < brana2_7bfdf39c-schema-create.sql
```

### 2. Create Tables

Execute files in alphabetical order (they are dependency-ordered):

```bash
for file in brana2_7bfdf39c.*.sql; do
  echo "Creating $(basename $file)"
  mysql -h <singlestore-host> -u <user> -p brana2_7bfdf39c < "$file"
done
```

### 3. Verify Schema

```sql
-- Check table count
SELECT COUNT(*) FROM information_schema.tables
WHERE table_schema = 'brana2_7bfdf39c';

-- Check storage engines
SELECT table_name,
       CASE WHEN create_options LIKE '%COLUMNSTORE%' THEN 'COLUMNSTORE'
            ELSE 'ROWSTORE' END AS storage_engine
FROM information_schema.tables
WHERE table_schema = 'brana2_7bfdf39c'
ORDER BY storage_engine, table_name;

-- Check shard keys
SELECT table_name, column_name
FROM information_schema.key_column_usage
WHERE table_schema = 'brana2_7bfdf39c'
  AND constraint_name LIKE '%shard%'
ORDER BY table_name;
```

## Migration Script

The migration was performed using the automated script:

```bash
uv run python migrate_mysql_to_singlestore.py
```

**Script location:** `/Users/npayares/benchmarking/migrate_mysql_to_singlestore.py`

## Application Migration Considerations

### 1. Foreign Key Enforcement
Since foreign keys are not enforced, ensure your application:
- Validates referential integrity before inserts/updates
- Handles cascading deletes manually
- Uses transactions for multi-table operations

### 2. AUTO_INCREMENT Sequences
SingleStore auto-increment may produce different sequence values in distributed mode:
- Values are guaranteed unique but may have gaps
- Do not rely on sequential IDs for ordering
- Use timestamp columns for time-based ordering

### 3. Partitioned Table Queries
Update queries that relied on partition pruning:
- Use shard key in WHERE clauses for optimal performance
- Example: `WHERE date >= '2024-01-01'` leverages date shard key

### 4. Transaction Isolation
SingleStore defaults to READ COMMITTED isolation:
- Review transactions requiring REPEATABLE READ or SERIALIZABLE
- Adjust isolation levels as needed per transaction

## Performance Optimization Tips

### 1. Leverage Shard Keys
Always include shard key columns in WHERE clauses:
```sql
-- Good: Uses shard key
SELECT * FROM transaction_lines_c1
WHERE date BETWEEN '2024-01-01' AND '2024-12-31';

-- Avoid: Full table scan across shards
SELECT * FROM transaction_lines_c1
WHERE amount > 1000;
```

### 2. COLUMNSTORE Query Patterns
For COLUMNSTORE tables:
- Prefer column-based projections (`SELECT col1, col2`)
- Use aggregations (SUM, AVG, COUNT)
- Leverage WHERE filters to reduce scan range

### 3. ROWSTORE Query Patterns
For ROWSTORE tables:
- Use indexed lookups
- Keep transactions small
- Batch inserts when possible

### 4. Join Optimization
- Co-locate related tables using the same shard key
- Example: `transaction_lines` and `transaction_lines_c*` both use `date`/`dossier_id`

## Verification Queries

### Check Table Sizes
```sql
SELECT table_name,
       table_rows,
       ROUND((data_length + index_length) / 1024 / 1024, 2) AS size_mb
FROM information_schema.tables
WHERE table_schema = 'brana2_7bfdf39c'
ORDER BY (data_length + index_length) DESC
LIMIT 20;
```

### Validate Referential Integrity
```sql
-- Example: Check for orphaned accounts
SELECT COUNT(*)
FROM accounts a
LEFT JOIN dossiers d ON a.dossier_id = d.id
WHERE d.id IS NULL;
```

## Next Steps

1. **Optimized Version:** Create an optimized schema variant with:
   - Columnstore sort keys for time-series tables
   - Reference tables for high-cardinality dimensions
   - Materialized views for common aggregations

2. **Data Migration:** Load data from MySQL using:
   - LOAD DATA for bulk imports
   - Pipelines for continuous replication
   - Application-level ETL

3. **Testing:** Benchmark query performance:
   - Run representative workload
   - Compare with MySQL baseline
   - Tune based on execution plans

## Support & Documentation

- **SingleStore Docs:** https://docs.singlestore.com/
- **Storage Engine Guide:** https://docs.singlestore.com/db/v8.0/en/create-a-database/physical-database-schema-design/concepts-of-physical-database-schema-design/choosing-a-columnstore-or-rowstore-table.html
- **Shard Keys:** https://docs.singlestore.com/db/v8.0/en/create-a-database/physical-database-schema-design/concepts-of-physical-database-schema-design/understanding-keys-and-indexes-in-singlestore.html

---

**Generated:** 2025-10-10
**MySQL Version:** 8.0+
**SingleStore Target:** 8.0+
**Total Schema Objects:** 378 tables
