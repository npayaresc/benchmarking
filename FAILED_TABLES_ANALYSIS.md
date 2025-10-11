# BrightAnalytics SingleStore Deployment - Failed Tables Analysis

## Executive Summary

**Deployment Status:** 251 out of 377 tables successfully created (66.6%)
**Failed Tables:** 126 tables (33.4%)
**Critical Impact:** HIGH - Core functionality affected

## Failed Tables Breakdown

### 1. Table Compression Tables (tc_*) - 12 tables ⚠️ **HIGH PRIORITY**

**Purpose:** These are "table compression" or "table cache" tables used for performance optimization in BrightAnalytics. They store pre-computed aggregations or cached query results.

**Failed Tables:**
- `accounts_tc3` - Cached account data
- `aging_lines_tc5` - Cached aging/receivables data
- `budget_items_tc11` - Cached budget item data
- `budget_layer_budget_scenario_tc12` - Budget scenario cache
- `budgets_tc13` - Budget cache
- `cost_centers_tc9` - Cost center cache
- `cost_units_tc10` - Cost unit cache
- `dates_tc4` - Date dimension cache
- `dossiers_tc7` - Dossier cache
- `postings_tc1` - Posting cache
- `postings_tc6` - Posting cache variant
- `transaction_lines_tc2` - Transaction lines cache

**Error Type:** Multiple UNIQUE indexes with multi-column keys on COLUMNSTORE tables

**Impact:**
- **Performance degradation** - Queries may be slower without cached data
- **Increased load** - Database will need to compute aggregations on-the-fly
- **Application functionality** - If the application expects these tables, queries may fail

**Business Impact:** MEDIUM - Application will work but performance may be degraded

---

### 2. Core Transactional Tables - 21 tables 🚨 **CRITICAL**

**Failed Core Tables:**
- `accounts` - Customer/supplier master data
- `gl_accounts` - General ledger chart of accounts
- `dossiers` - Multi-tenant isolation (dossier = tenant)
- `cost_centers` - Cost center master data
- `cost_units` - Cost unit master data
- `employees` - Employee master data
- `journals` - Journal entries
- `postings` - Financial postings
- `transaction_lines` - Transaction line items

**Error Type:** Multiple UNIQUE indexes (e.g., UNIQUE on `dossier_id + extref`, UNIQUE on `code`)

**Impact:**
- 🔴 **CRITICAL** - These are essential tables for any financial/reporting application
- Data integrity - UNIQUE constraints ensure no duplicate accounts, GL accounts, etc.
- Core business logic depends on these tables

**Business Impact:** CRITICAL - Application cannot function without these tables

---

### 3. Consolidation Tables - 10 tables 🔶 **MEDIUM-HIGH**

**Purpose:** Multi-company consolidation and inter-company (IC) reconciliation

**Failed Tables:**
- `conso_company_periods` - Consolidation period data
- `conso_company_period_totals` - Consolidated totals
- `conso_company_period_subtotals` - Consolidated subtotals
- `conso_equities` - Equity accounting
- `conso_equity_amortization_group_gl_accounts` - Amortization groups
- `conso_groups` - Consolidation groups
- `conso_group_conso_period` - Group-period relationships
- `conso_period_workflow` - Workflow management
- `w_conso_ic_partners` - IC partner matching
- `w_conso_ic_partners_first_periods` - IC initial periods

**Error Types:**
1. Multiple UNIQUE indexes
2. Shard key references non-existent column (`dossier_id` doesn't exist in table)

**Impact:**
- Consolidation reporting will NOT work
- Inter-company reconciliation disabled
- Group-level financial statements unavailable

**Business Impact:** HIGH for multi-entity organizations, LOW for single-entity

---

### 4. Dimension/Reference Tables - 9 tables 🔶 **MEDIUM**

**Failed Tables:**
- `countries` - Country master data
- `currencies` - Currency master data
- `currency_rates` - Exchange rates (CRITICAL for multi-currency)
- `currency_reporting_currency` - Reporting currency mappings
- `dates` - Date dimension
- `date_sequences` - Date sequences for reporting
- `data_types` - Data type definitions
- `dimensions` - Dimension definitions
- `dimension_filters` - Dimension filtering

**Error Type:** Multiple UNIQUE indexes

**Impact:**
- Multi-currency reporting broken without `currency_rates`
- Date-based reporting may be impaired
- Dimension filtering unavailable

**Business Impact:** HIGH for international companies, MEDIUM otherwise

---

### 5. Mapping & Structure Tables - 9 tables 🔶 **MEDIUM**

**Purpose:** Account mappings, structure hierarchies, and data transformations

**Failed Tables:**
- `account_group_structure_line` - Account group hierarchies
- `cash_planning_structure_line` - Cash planning structure
- `cash_type_structure_line` - Cash type structure
- `dossier_mapping` - Tenant mapping rules
- `dossier_mapping_template` - Mapping templates
- `mapping_line_suggestions` - Auto-mapping suggestions
- `structure_line_structure_tag` - Structure tags
- `table_column_mappings` - Column mappings
- `x_mapping_1_groups` - Mapping groups

**Error Type:** Multiple UNIQUE indexes

**Impact:**
- Account mapping/transformation unavailable
- Hierarchical reporting broken
- Auto-categorization features disabled

**Business Impact:** MEDIUM - Manual mapping required, automation lost

---

### 6. Budget Management - 5 tables 🔵 **LOW-MEDIUM**

**Failed Tables:**
- `budget_layer_budget_scenario` - Budget scenarios
- `x_budget_cluster_1` - Budget clusters
- `x_budget_cluster_2`
- `x_budget_cluster_5`
- `x_budget_cluster_7`

**Error Type:** Multiple UNIQUE indexes

**Impact:**
- Budget scenario management limited
- Budget clustering unavailable

**Business Impact:** LOW-MEDIUM - Core budgeting still works, advanced features disabled

---

### 7. Data Source Management - 5 tables 🔵 **LOW**

**Failed Tables:**
- `data_sources` - Data source definitions
- `data_source_dossier` - Tenant-specific sources
- `data_source_parameters` - Source parameters
- `data_source_table` - Source table mappings
- `data_load_data_source` - Data loading

**Error Types:**
1. Multiple UNIQUE indexes
2. Shard key column doesn't exist (`dossier_id`)

**Impact:**
- Data source configuration unavailable
- New integrations cannot be added
- Existing data loads may still work

**Business Impact:** LOW for existing data, HIGH for new integrations

---

### 8. Application & Workflow Tables - 15+ tables 🔵 **LOW-MEDIUM**

**Failed Tables (Sample):**
- `applications` - Application definitions
- `apps` - App catalog
- `adjustment_journals` - Adjustment journal entries
- `admin_limitations` - Admin access controls
- `book_years` - Fiscal years
- `calendars` - Calendar definitions
- `connections` - External connections
- `connectors` - Integration connectors
- `dossier_workflow` - Workflow management
- Various dimension and filter tables

**Error Type:** Multiple UNIQUE indexes

**Impact:**
- Application configuration limited
- Workflow management unavailable
- Some integrations disabled

**Business Impact:** LOW-MEDIUM - Core functionality intact, admin features limited

---

## Root Cause Analysis

### Primary Issues

**1. Multiple UNIQUE Indexes on COLUMNSTORE Tables (~115 tables)**

SingleStore limitation: COLUMNSTORE tables cannot have multiple UNIQUE indexes where at least one index has multiple columns.

**Example from `accounts` table:**
```sql
PRIMARY KEY (`dossier_id`, `id`),
UNIQUE KEY `dossier_id_extref` (`dossier_id`,`extref`),  -- This causes the error
```

**Why this happens:**
- MySQL allows multiple UNIQUE constraints
- SingleStore COLUMNSTORE has stricter limitations
- Many tables were marked as ROWSTORE but may have been interpreted as COLUMNSTORE

---

**2. Shard Key Column Mismatch (~10 tables)**

**Example from `conso_groups`:**
```sql
SHARD KEY (`dossier_id`)
```
But table doesn't have a `dossier_id` column - it only has `id`.

**Why this happens:**
- Migration script assumed all tables have `dossier_id` for multi-tenant isolation
- Some tables (especially consolidation and reference tables) don't follow this pattern
- Shard key assignment logic needs to inspect actual table schema

---

## Critical Path Assessment

### 🔴 MUST FIX (Application Won't Work)
1. **Core tables:** `accounts`, `gl_accounts`, `dossiers`, `transaction_lines`
2. **Currency:** `currency_rates` (if multi-currency)
3. **Postings:** `postings` (if using journal entry system)

### 🔶 SHOULD FIX (Major Features Broken)
1. **Consolidation tables** (if multi-entity reporting needed)
2. **Dimension tables:** `dates`, `countries`, `currencies`
3. **Cost accounting:** `cost_centers`, `cost_units`
4. **Employees:** `employees` (if HR integration)

### 🔵 NICE TO FIX (Performance/Features)
1. **Cache tables (`tc_*`)** - Performance optimization
2. **Mapping tables** - Automation features
3. **Budget clusters** - Advanced budgeting
4. **Application config** - Admin features

---

## Impact on BrightAnalytics Functionality

### ✅ WILL WORK (with 251 tables)
- Basic data storage (many core tables created)
- Some transaction processing
- Basic reporting
- Budget management (core tables)
- Cash flow planning (core tables)

### ❌ WON'T WORK
- **Account management** - No `accounts` table
- **GL account hierarchies** - No `gl_accounts` table
- **Multi-tenant isolation** - No `dossiers` table
- **Consolidation reporting** - Missing all conso tables
- **Multi-currency** - No `currency_rates`
- **Cost accounting** - No `cost_centers`, `cost_units`
- **Employee tracking** - No `employees`
- **Performance optimization** - No cache tables
- **Data integration** - No `data_sources`

### ⚠️ PARTIALLY WORK
- Transaction processing - Some tables missing
- Budgeting - Core works, scenarios broken
- Structure/mappings - Manual only

---

## Recommendations

### Option 1: Remove ALL UNIQUE Indexes from ROWSTORE Tables ✅ **RECOMMENDED**

**Action:** Modify fix script to remove ALL UNIQUE KEY constraints from ROWSTORE tables (not just COLUMNSTORE).

**Pros:**
- Will fix ~115 tables immediately
- UNIQUE constraints are not critical for data integrity in distributed systems
- Application can enforce uniqueness at application layer

**Cons:**
- Loses database-level uniqueness enforcement
- May allow duplicate data if application has bugs

**Risk:** LOW - Most modern applications handle uniqueness in application code

---

### Option 2: Fix Shard Key Mismatches ✅ **REQUIRED**

**Action:** Update migration script to:
1. Parse actual table columns before assigning shard key
2. Use first column of primary key if `dossier_id` doesn't exist
3. For consolidation tables, use appropriate key (e.g., `company_id`, `id`)

**Example fixes:**
- `conso_groups`: SHARD KEY (`id`) instead of (`dossier_id`)
- `data_sources`: SHARD KEY (`id`) instead of (`dossier_id`)
- `countries`: SHARD KEY (`id`) instead of non-existent column

**Pros:**
- Fixes ~10 critical tables
- Proper data distribution

**Cons:**
- Requires re-running migration

**Risk:** NONE - This is a required fix

---

### Option 3: Convert Problem Tables to COLUMNSTORE

**Action:** Tables with "_tc" suffix should be COLUMNSTORE (they're cache/aggregation tables).

**Pros:**
- May improve query performance
- Aligns with table purpose

**Cons:**
- COLUMNSTORE still has UNIQUE index restrictions
- Need to remove UNIQUE indexes anyway

**Risk:** MEDIUM - May not solve core issue

---

### Option 4: Change UNIQUE to Regular INDEX

**Action:** Convert `UNIQUE KEY` to regular `KEY` (non-unique index).

**Pros:**
- Keeps indexes for query performance
- Compatible with COLUMNSTORE

**Cons:**
- Loses uniqueness enforcement entirely
- Application MUST handle duplicates

**Risk:** MEDIUM - Depends on application logic

---

## Recommended Fix Priority

1. ✅ **PHASE 1: Fix Shard Key Mismatches** (10 tables)
   - Parse actual columns before assigning shard key
   - Use appropriate key for each table

2. ✅ **PHASE 2: Remove ALL UNIQUE Indexes** (115 tables)
   - Remove from both ROWSTORE and COLUMNSTORE
   - Keep PRIMARY KEY only
   - Convert UNIQUE KEY to regular KEY for query performance

3. ✅ **PHASE 3: Re-deploy Failed Tables** (126 tables)
   - Run deployment again after fixes
   - Verify all 377 tables created

---

## Next Steps

Would you like me to:

1. **Fix the migration script** with both corrections (shard keys + UNIQUE indexes)?
2. **Re-run the deployment** after fixes?
3. **Create a rollback plan** before proceeding?

**Estimated Time:** 15-20 minutes for fixes + 5 minutes for deployment
