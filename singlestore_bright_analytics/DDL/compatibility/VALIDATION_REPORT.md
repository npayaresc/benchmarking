# SingleStore Schema Validation Report

**Generated:** 2025-10-10

**Based on:** SingleStore Best Practices (2024-2025)

## Executive Summary

- **Total Tables:** 377
- **Critical Issues:** 0
- **Warnings:** 54
- **Informational:** 441
- **Best Practices Applied:** 88

## Detailed Table Analysis

### `account_group_structure_line`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: account_group_id_structure_line_id and account_group_structure_line_account_group_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `account_groups`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `accounts`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `accounts_tc3`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `adjustment_journal_app`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `adjustment_journals`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `admin_limitation_dossier`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `admin_limitations`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `aging_lines`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `aging_lines_c10`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `aging_lines_c9`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `aging_lines_tc5`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `aging_terms`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `app_data_limitation`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `app_data_set`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `app_default_gl_accounts`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `app_fact_data_set`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `app_metric_group`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: app_id_metric_group_id and app_ratio_group_app_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `app_structure`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `applications`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `apps`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `book_periods`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: book_periods_book_year_id_foreign and book_year_id_calendar_date

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `book_years`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: dossier_id_year and dossier_id_start_date_end_date

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `budget_item_x_input_table`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `budget_items`

#### 🟡 WARNING

**Indexes:** Table has 14 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `budget_items_tc11`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `budget_layer_budget_scenario`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: budget_layer_id_budget_scenario_id and budget_layer_budget_scenario_budget_layer_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `budget_layer_budget_scenario_tc12`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `budget_layers`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `budget_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `budget_lines_c42`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `budget_scenarios`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `budget_statuses`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `budget_types`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `budgets`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: budgets_dossier_id_foreign and status_filter

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `budgets_tc13`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `calendar_period_groupings`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `calendar_table_column`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `calendars`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `cash_actuals`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Storage Engine:** COLUMNSTORE with updated_at column

💡 *COLUMNSTORE is optimized for append-only workloads. Frequent updates degrade performance. Consider ROWSTORE if updates are common.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `cash_layers`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `cash_lines`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `cash_planning_dossier`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: cash_planning_id_dossier_id and cash_planning_dossier_cash_planning_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `cash_planning_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `cash_planning_structure_line`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: cash_planning_id_structure_line_id and cash_planning_structure_line_cash_planning_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `cash_plannings`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `cash_type_structure_line`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: cash_type_id_structure_line_id and cash_type_structure_line_cash_type_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `cash_types`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `cluster_table_columns`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `cluster_table_data_set`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: cluster_table_id_data_set_id and cluster_table_data_set_cluster_table_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `cluster_table_filter`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: cluster_table_id_filter_id and cluster_table_filter_cluster_table_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `cluster_table_sources`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `cluster_tables`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `comment_data_set_columns`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `comment_data_sets`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `companies`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `company_acquisitions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `company_locks`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: company_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `company_transactions`

#### 🟡 WARNING

**Multi-Tenant:** Tenant column company_id not in shard key

💡 *Add company_id to shard key for tenant isolation: SHARD KEY (`company_id`) or SHARD KEY (`company_id`, `id`)*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

---

### `connections`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `connectors`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `conso_company_period_overrules`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: company_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `conso_company_period_subtotals`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: company_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `conso_company_period_totals`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: company_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `conso_company_periods`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: conso_company_periods_conso_period_id_foreign and conso_company_id_conso_period_id

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: company_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `conso_equities`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `conso_equity_amortization_group_gl_accounts`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `conso_equity_amortization_groups`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `conso_equity_goodwill_lines`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `conso_group_conso_period`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `conso_group_limitations`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `conso_groups`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `conso_levels`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `conso_period_workflow`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `conso_periods`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `cost_centers`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `cost_centers_tc9`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `cost_units`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `cost_units_tc10`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `course_video`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `courses`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `currency_rates`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `currency_reporting_currency`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_limitation_values`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_limitations`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_load_data_source`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: data_load_id_data_source_id and data_load_data_source_data_load_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `data_load_items`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_load_scheduled_task_items`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_load_scheduled_tasks`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_loads`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_ranges`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_schema_components`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_set_compression_clusters`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_set_compression_dossier`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `data_set_compression_table_column`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: data_set_compression_id_data_set_id_table_column_id and ds_compression_table_column_data_set_compression_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `data_set_compressions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_set_related_data_set`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: data_set_id_related_data_set_id and data_set_related_data_set_data_set_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `data_set_relation_conditions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_set_relation_fact_data_set`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_set_relations`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_set_schema_positions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_sets`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_source_columns`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_source_dossier`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: data_source_id_dossier_id and data_source_dossier_data_source_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `data_source_filters`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_source_load_filters`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_source_parameters`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `data_source_table`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: data_source_id_table_id and data_source_table_data_source_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `data_sources`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `date_sequences`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: year_quarter_order_date and year_quarter_order_year_month_order_date

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `dates`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `dates_tc4`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `dimension_filter_segment_preset`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `dimension_filters`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `dimension_labels`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `dimension_topics`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `dimensions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `dossier_analytical_dimensions`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `dossier_health_check`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: dossier_id_health_check_id and dossier_health_check_dossier_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `dossier_mapping`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `dossier_mapping_template`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `dossier_workflow`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `dossiers`

#### 🟡 WARNING

**Multi-Tenant:** Tenant column company_id not in shard key

💡 *Add company_id to shard key for tenant isolation: SHARD KEY (`company_id`) or SHARD KEY (`company_id`, `id`)*

**Indexes:** Table has 12 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: dossiers_company_id_foreign and company_id

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `dossiers_tc7`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `dynamic_metrics`

#### 🔵 INFO

**Storage Engine:** COLUMNSTORE with updated_at column

💡 *COLUMNSTORE is optimized for append-only workloads. Frequent updates degrade performance. Consider ROWSTORE if updates are common.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `employees`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `excluded_postings`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: dossier_id_posting_extref and excluded_postings_dossier_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `external_pipelines`

#### 🔵 INFO

**Storage Engine:** COLUMNSTORE with updated_at column

💡 *COLUMNSTORE is optimized for append-only workloads. Frequent updates degrade performance. Consider ROWSTORE if updates are common.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `external_saldos`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `failed_jobs`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `files`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `filter_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `filters`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `geolocations`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `gl_account_gl_account_tag`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `gl_account_ic_gl_account`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `gl_account_tag_gl_account_template_line`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `gl_account_tag_matching_group`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `gl_account_tags`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `gl_account_template_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `gl_account_templates`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `gl_accounts`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `health_check_batches`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `health_check_items`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `health_check_result_items`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `health_check_results`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `health_checks`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `historical_transaction_lines`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `ic_excluded_transaction_lines`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `ic_match_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `ic_matches`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `ic_partners`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `ic_transaction_line_match_suggestions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `ic_transaction_lines`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: dossier_id_extref_matching_group_id and dossier_id_account_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `ic_variance_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `ic_variances`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `input_table_type_groups`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `input_table_types`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `input_tables`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `input_translations`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `journal_category_matching_group`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `journals`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `locked_transaction_lines`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `mapping_groups`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `mapping_line_suggestions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `mapping_rules`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `mapping_template_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `mapping_templates`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `mappings`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `matching_groups`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `measure_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `measures`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `metric_group_used_metric_group`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `metric_groups`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `migrations`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `model_has_calendars`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `model_has_dimension_filters`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `model_has_dimensions`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `model_has_filters`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `model_has_module`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `model_has_periods`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `model_has_permissions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `model_has_roles`

#### 🟡 WARNING

**Primary Key:** Wide primary key with 4 columns

💡 *Wide primary keys increase index overhead. Consider using surrogate key (id) if appropriate.*

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `notifications`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `oauth_access_tokens`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `oauth_auth_codes`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `oauth_clients`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `oauth_personal_access_clients`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `oauth_refresh_tokens`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `payment_terms`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `pending_task_items`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `pending_tasks`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `period_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `periods`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `permissions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `postings`

#### 🟡 WARNING

**Indexes:** Table has 19 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: dossier_id_extref and dossier_id_book_year_book_period

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: dossier_id_extref and finance_process

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: dossier_id_extref and dossier_id_journal_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: dossier_id_extref and index_pl_bs_admin_overview

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: dossier_id_book_year_book_period and finance_process

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: dossier_id_book_year_book_period and dossier_id_journal_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: dossier_id_book_year_book_period and index_pl_bs_admin_overview

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: finance_process and dossier_id_journal_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: finance_process and index_pl_bs_admin_overview

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: postings_original_dossier_id_foreign and original_dossier_original_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: dossier_id_journal_extref and index_pl_bs_admin_overview

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `postings_tc1`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `postings_tc6`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `projects`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `ratio_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `ratios`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `references`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `role_has_permissions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `roles`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `segment_presets`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `service_accounts`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `sessions`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `settings`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `structure_levels`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `structure_line_mappings`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `structure_line_structure_tag`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: structure_line_id_structure_tag_id and structure_line_structure_tag_structure_line_id_foreign

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `structure_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `structure_tags`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `structures`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `table_column_input_options`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `table_column_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `table_column_mappings`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `table_column_table_compression`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: table_column_id_table_compression_id and table_column_table_compression_table_column_id

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `table_columns`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

**Indexes:** Potentially redundant indexes: table_id_name_unique and table_id_field_unique

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

---

### `table_compressions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `table_groups`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `tables`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `tax_rates`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `template_has_model`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `templates`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `thread_anomalies`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `thread_comments`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `thread_model_filters`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `threads`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines`

#### 🟡 WARNING

**Indexes:** Table has 12 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Indexes:** Potentially redundant indexes: dossier_id_extref and dossier_id_posting_extref_amount

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: transaction_lines_parent_dossier_id_foreign and parent_dossier_id_account_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: transaction_lines_parent_dossier_id_foreign and parent_dossier_id_cc_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: transaction_lines_parent_dossier_id_foreign and parent_dossier_id_cu_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: transaction_lines_parent_dossier_id_foreign and drill_down

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: transaction_lines_parent_dossier_id_foreign and parent_dossier_id_project_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: parent_dossier_id_account_extref and parent_dossier_id_cc_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: parent_dossier_id_account_extref and parent_dossier_id_cu_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: parent_dossier_id_account_extref and drill_down

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: parent_dossier_id_account_extref and parent_dossier_id_project_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: parent_dossier_id_cc_extref and parent_dossier_id_cu_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: parent_dossier_id_cc_extref and drill_down

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: parent_dossier_id_cc_extref and parent_dossier_id_project_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: parent_dossier_id_cu_extref and drill_down

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: parent_dossier_id_cu_extref and parent_dossier_id_project_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

**Indexes:** Potentially redundant indexes: drill_down and parent_dossier_id_project_extref

💡 *Review if both indexes are needed. Leading column match means one may be redundant.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `transaction_lines_c1`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c11`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c12`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c13`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c2`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c20`

#### 🟡 WARNING

**Indexes:** Table has 11 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c21`

#### 🟡 WARNING

**Indexes:** Table has 12 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c22`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c23`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c26`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c29`

#### 🟡 WARNING

**Indexes:** Table has 13 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c3`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c30`

#### 🟡 WARNING

**Indexes:** Table has 14 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c31`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c32`

#### 🟡 WARNING

**Indexes:** Table has 13 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c33`

#### 🟡 WARNING

**Indexes:** Table has 14 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c34`

#### 🟡 WARNING

**Indexes:** Table has 11 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c35`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c37`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c38`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c39`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c4`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c40`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c41`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c43`

#### 🟡 WARNING

**Indexes:** Table has 11 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c44`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c45`

#### 🟡 WARNING

**Indexes:** Table has 12 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c46`

#### 🟡 WARNING

**Indexes:** Table has 13 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c47`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c48`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c7`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_c8`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `transaction_lines_tc2`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `user_video`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `videos`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `view_columns`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `view_groups`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `views`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `w_conso_ic_partners`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: company_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `w_conso_ic_partners_first_periods`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: company_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `webhook_calls`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `webhook_events`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `webhook_subscriptions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `widget_columns`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `widget_dimensions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `widget_options`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `widget_positions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `widget_serie_conditions`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `widget_serie_groups`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `widget_series`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `widgets`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `workflow_conso_methods`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `workflows`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_book_lines`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_book_periods`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_budget_cluster_1`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_budget_cluster_2`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_budget_cluster_5`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_budget_cluster_7`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_budget_import_1`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_budget_import_2`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_budget_import_5`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_budget_import_7`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cash_lines`

#### 🔵 INFO

**Sort Key:** Sort key date differs from shard key dossier_id

💡 *Setting shard key and sort key on the same column improves data compression and query performance.*

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_01988f81215642f288df65de04ac4684`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_06bc62e40bc6d2c2dbb5d66d0356839a`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_115e3d0c9490d72a77ed8f50fedd6271`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_16f856b420d00f8e1f0d7c9c520c061f`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_2b0baee71bad4f80a01b6e3ba86e2e47`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_300cfc690dcd9d0d9f5ea747b277441c`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

**Indexes:** Table has 11 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_486ce830b24a1b4522baa45d0e7c5436`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_542bac18644607b7f860612f1f5627c3`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_6e4e69441d1d6d837944723ef27c4df5`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_70c78f8c9412278cf3f038cd47b52532`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_8ad6616a3196bbacb315a1bf0773336a`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_abb40a4ebc652e1bb58f7b283950ae5d`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_b8f29352c6a5ed781f9770776c0a5f71`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_bc26e3bcb58bc744cb9543f348db4b12`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_bf6aafa0a479cbf17fa467ae0db593d4`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_bfa048a72ad722862119405831caae93`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_c03f66a86e21bf3e96092e8d4526143a`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_c0c7473b1046566df6e84fe84b8dcb1f`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_cb08b76a3d5c55ad4ac246eafcad68bf`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_d0c2da4b8c74a167b8542244e9bb221f`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_d0d4f14ab95bad7f0fb0e9e7ba4ca2fe`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

**Indexes:** Table has 11 indexes

💡 *Too many indexes increase write overhead. Review and remove unused indexes.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_df6dc657a7f7457dc996c39b1403b117`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_e737c2aad9a3b757cfbea6e867e710c7`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_ee810922807fccee9e1e5bdbdb9895c6`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_f90ac97b7ba03cbc1d0b731f220a7272`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_cluster_fed776853b46c91e9de97aee6458d639`

#### 🟡 WARNING

**Primary Key:** No primary key defined

💡 *Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `x_comment_data_set_1`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_comment_data_set_2`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_comment_data_set_3`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_currency_rates`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_input_table_1`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_input_table_10`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_input_table_3`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_input_table_6`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_input_table_7`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_input_table_8`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_input_table_9`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_mapping_1_group_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_mapping_1_groups`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_mapping_1_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_mapping_2_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_mapping_5_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_13_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_14_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_15_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_16_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_25_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_26_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_27_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_28_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_29_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_30_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_31_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_32_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_33_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_34_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_35_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_36_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_38_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_39_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_40_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_41_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_43_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_44_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_45_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `x_structure_level_46_lines`

#### 🔵 INFO

**Multi-Tenant:** No tenant identifier found

💡 *If this is tenant-specific data, add tenant_id/dossier_id column for data isolation.*

---

### `y_caching_gl_account_names`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `y_classification_tussentabel`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `y_dim_trans_type`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `y_esg_employees`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `y_esg_energy`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `y_esg_fleet`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `y_esg_mvp`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `y_gl_account_general`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `y_gl_accounts_initial`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `y_quantities_input`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

### `y_translations_fr`

#### 🔵 INFO

**Primary Key:** Composite primary key includes id column

💡 *Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses.*

#### 🟢 SUCCESS

**Multi-Tenant:** Tenant isolation via shard key: dossier_id

💡 *Good! Tenant data is isolated across partitions for better performance and security.*

---

