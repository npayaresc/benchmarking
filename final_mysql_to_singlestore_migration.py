#!/usr/bin/env python3
"""
Final MySQL to SingleStore Migration Script
============================================

Comprehensive migration script that transforms MySQL DDL files to SingleStore format
with all production-ready fixes and optimizations discovered during testing.

Features:
- Removes MySQL partitioning and converts to shard keys
- Converts InnoDB to ROWSTORE/COLUMNSTORE based on usage patterns
- Removes foreign key constraints (SingleStore reference-only)
- Removes all UNIQUE KEY constraints (SingleStore limitation)
- Fixes PRIMARY KEY/SHARD KEY column mismatches
- Adds PRIMARY KEYs to junction tables
- Removes redundant KEY definitions
- Fixes SORT KEY column references
- Proper formatting and validation

Usage:
    python final_mysql_to_singlestore_migration.py

Output:
    Creates DDL files in: singlestore_bright_analytics/DDL/production/
"""

import re
from pathlib import Path
from typing import Tuple, Set, List
from datetime import datetime


class FinalSingleStoreMigration:
    """Complete MySQL to SingleStore migration with all production fixes."""

    def __init__(self, source_dir: str, output_dir: str):
        self.source_dir = Path(source_dir)
        self.output_dir = Path(output_dir)
        self.output_dir.mkdir(parents=True, exist_ok=True)

        self.stats = {
            'files_processed': 0,
            'partitions_removed': 0,
            'foreign_keys_removed': 0,
            'unique_keys_removed': 0,
            'shard_keys_added': 0,
            'sort_keys_added': 0,
            'primary_keys_fixed': 0,
            'primary_keys_added': 0,
            'redundant_keys_removed': 0,
            'columnstore_tables': 0,
            'rowstore_tables': 0
        }

    def extract_columns(self, sql: str) -> List[str]:
        """Extract all column names from CREATE TABLE definition."""
        columns = []

        # Find the CREATE TABLE section
        create_start = sql.find('CREATE TABLE')
        if create_start == -1:
            return columns

        # Find the end - before SHARD KEY or closing )
        shard_key_pos = sql.find('SHARD KEY', create_start)
        primary_key_pos = sql.find('PRIMARY KEY', create_start)

        end_pos = len(sql)
        if shard_key_pos > -1:
            end_pos = min(end_pos, shard_key_pos)
        if primary_key_pos > -1:
            end_pos = min(end_pos, primary_key_pos)

        # Extract the table body
        table_body = sql[create_start:end_pos]

        # Match column lines
        for line in table_body.split('\n'):
            match = re.match(
                r'\s*`([^`]+)`\s+(?:bigint|int|varchar|decimal|tinyint|timestamp|text|date|datetime|double|float|enum|set|char|blob|smallint|mediumint|longtext|mediumtext)',
                line,
                re.IGNORECASE
            )
            if match:
                col_name = match.group(1)
                if col_name not in columns:
                    columns.append(col_name)

        return columns

    def remove_partitioning(self, sql: str) -> str:
        """Remove MySQL PARTITION BY clauses using manual parsing."""
        pattern = re.compile(r'\bPARTITION\s+BY\s+(?:RANGE|LIST|HASH|KEY)', re.IGNORECASE)
        match = pattern.search(sql)

        if not match:
            return sql

        start_pos = match.start()
        pos = match.end()
        paren_count = 0
        first_group_closed = False

        while pos < len(sql):
            char = sql[pos]
            if char == '(':
                paren_count += 1
            elif char == ')':
                paren_count -= 1
                if paren_count == 0:
                    if not first_group_closed:
                        first_group_closed = True
                    else:
                        end_pos = pos + 1
                        sql = sql[:start_pos] + sql[end_pos:]
                        self.stats['partitions_removed'] += 1
                        break
            pos += 1

        return sql

    def extract_partition_key(self, sql: str) -> Tuple[str, str]:
        """Extract partition key from PARTITION BY clause."""
        partition_match = re.search(
            r'PARTITION\s+BY\s+(?:RANGE|LIST|HASH|KEY)\s*\(([^)]+)\)',
            sql,
            re.IGNORECASE
        )

        if partition_match:
            key_expr = partition_match.group(1)
            # Extract column name from expressions like "year(`date`)"
            col_match = re.search(r'`([^`]+)`', key_expr)
            if col_match:
                return col_match.group(1), 'partition'

        return None, None

    def remove_foreign_keys(self, sql: str) -> str:
        """Remove all FOREIGN KEY constraints."""
        # Pattern to match entire CONSTRAINT ... FOREIGN KEY ... REFERENCES ... clause
        fk_pattern = re.compile(
            r',?\s*CONSTRAINT\s+`[^`]+`\s+FOREIGN KEY\s*\([^)]+\)\s+REFERENCES\s+`[^`]+`\s*\([^)]+\)(?:\s+ON\s+(?:DELETE|UPDATE)\s+(?:CASCADE|SET NULL|NO ACTION|RESTRICT))*',
            re.IGNORECASE | re.MULTILINE
        )

        matches = list(fk_pattern.finditer(sql))
        for match in reversed(matches):
            sql = sql[:match.start()] + sql[match.end():]
            self.stats['foreign_keys_removed'] += 1

        return sql

    def remove_unique_keys(self, sql: str, columns: List[str], table_name: str) -> str:
        """Remove all UNIQUE KEY constraints, but convert first one to PRIMARY KEY if no PK exists."""
        # Tables that should NOT have UNIQUE KEY converted to PRIMARY KEY
        no_pk_conversion = ['sessions']

        # Check if PRIMARY KEY already exists
        has_pk = bool(re.search(r'PRIMARY KEY', sql, re.IGNORECASE))

        unique_pattern = re.compile(
            r',?\s*UNIQUE\s+KEY\s+`[^`]+`\s*\(([^)]+)\)\s*,?',
            re.IGNORECASE | re.MULTILINE
        )

        matches = list(unique_pattern.finditer(sql))

        # If no PRIMARY KEY, convert first UNIQUE KEY to PRIMARY KEY (unless excluded)
        if not has_pk and matches and table_name not in no_pk_conversion:
            first_unique = matches[0]
            unique_cols_raw = first_unique.group(1)
            unique_cols = [c.strip().strip('`') for c in unique_cols_raw.split(',')]
            old_unique = first_unique.group(0)

            # Special case for template_has_model: use specific PRIMARY KEY columns
            if table_name == 'template_has_model':
                pk_cols = ['model_type', 'template_id', 'original_model_id']
            # For multi-tenant tables, prioritize dossier_id/company_id
            # Don't use hash as PRIMARY KEY if dossier_id/company_id exists
            elif 'dossier_id' in columns and 'dossier_id' not in unique_cols:
                # Use dossier_id as PRIMARY KEY instead of the UNIQUE KEY
                if 'id' in columns:
                    pk_cols = ['dossier_id', 'id']
                else:
                    pk_cols = ['dossier_id']
            elif 'company_id' in columns and 'company_id' not in unique_cols:
                # Use company_id as PRIMARY KEY instead of the UNIQUE KEY
                if 'id' in columns:
                    pk_cols = ['company_id', 'id']
                else:
                    pk_cols = ['company_id']
            else:
                pk_cols = unique_cols

            # Check if old_unique has a comma (at start or end)
            has_comma = ',' in old_unique

            # Build PRIMARY KEY with comma
            pk_cols_str = '`, `'.join(pk_cols)
            if has_comma:
                new_pk = f"  PRIMARY KEY (`{pk_cols_str}`),"
            else:
                new_pk = f"  PRIMARY KEY (`{pk_cols_str}`)"

            sql = sql.replace(old_unique, new_pk, 1)
            self.stats['primary_keys_added'] += 1

            # Remove remaining UNIQUE KEYs
            matches = matches[1:]

        # Remove all UNIQUE KEYs
        for match in reversed(matches):
            sql = sql[:match.start()] + sql[match.end():]
            self.stats['unique_keys_removed'] += 1

        return sql

    def add_tenant_column_to_primary_key(self, sql: str, columns: List[str], table_name: str) -> str:
        """Add dossier_id or company_id as first column in PRIMARY KEY for multi-tenant tables."""
        # Exclude tables that should not have tenant column in PRIMARY KEY
        exclude_tables = ['dossiers']
        if table_name in exclude_tables:
            return sql

        # Check if table has tenant column
        tenant_col = None
        if 'dossier_id' in columns:
            tenant_col = 'dossier_id'
        elif 'company_id' in columns:
            tenant_col = 'company_id'

        if not tenant_col:
            return sql

        # Check if PRIMARY KEY exists
        pk_match = re.search(r'PRIMARY KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if not pk_match:
            return sql

        pk_cols_raw = pk_match.group(1)
        pk_cols = [c.strip().strip('`') for c in pk_cols_raw.split(',')]

        # If tenant column is already first, nothing to do
        if pk_cols[0] == tenant_col:
            return sql

        # If tenant column is in PK but not first, reorder
        if tenant_col in pk_cols:
            pk_cols.remove(tenant_col)

        # Add tenant column as first column
        new_pk_cols = [tenant_col] + pk_cols

        # Build new PRIMARY KEY
        old_pk = pk_match.group(0)
        new_pk_cols_str = '`, `'.join(new_pk_cols)
        new_pk = f"PRIMARY KEY (`{new_pk_cols_str}`)"

        sql = sql.replace(old_pk, new_pk)

        return sql

    def determine_storage_engine(self, table_name: str, sql: str) -> str:
        """Determine appropriate storage engine based on table usage patterns."""
        table_lower = table_name.lower()

        # _tc tables (table compression variants) are always ROWSTORE, regardless of other patterns
        if '_tc' in table_lower:
            self.stats['rowstore_tables'] += 1
            return 'ROWSTORE'

        # Tables that should be ROWSTORE despite matching patterns
        rowstore_exceptions = [
            'app_fact_data_set', 'app_metric_group', 'data_set_relation_fact_data_set',
            'metric_group_used_metric_group', 'metric_groups', 'y_dim_trans_type'
        ]
        if table_name in rowstore_exceptions:
            self.stats['rowstore_tables'] += 1
            return 'ROWSTORE'

        # COLUMNSTORE patterns (analytical, time-series, large fact tables)
        columnstore_patterns = [
            'fact_', 'dim_', 'staging_', 'history', 'archive',
            'log_', 'event_', 'metric_', 'sensor_', 'analytics',
            'report_', 'summary_', 'aggregate_', 'snapshot_',
            '_lines',  # All *_lines tables (transaction_lines, aging_lines, cash_lines, budget_lines, book_lines, etc.)
            'dynamic_metric', 'external_pipeline',
            'cash_actual'
        ]

        if any(pattern in table_lower for pattern in columnstore_patterns):
            self.stats['columnstore_tables'] += 1
            return 'COLUMNSTORE'

        # Default to ROWSTORE for transactional tables
        self.stats['rowstore_tables'] += 1
        return 'ROWSTORE'

    def add_sort_key(self, sql: str, columns: List[str], storage_engine: str) -> str:
        """Add SORT KEY to COLUMNSTORE tables."""
        if storage_engine != 'COLUMNSTORE':
            return sql

        # Check if SORT KEY already exists
        if re.search(r'SORT KEY', sql, re.IGNORECASE):
            # Validate the SORT KEY references existing columns
            sort_match = re.search(r'SORT KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
            if sort_match:
                sort_cols = [c.strip().strip('`') for c in sort_match.group(1).split(',')]
                invalid_cols = [c for c in sort_cols if c not in columns]

                if invalid_cols:
                    # Fix invalid SORT KEY
                    # Look for date columns
                    date_cols = [c for c in columns if 'date' in c.lower() or c in ['created_at', 'updated_at']]
                    if date_cols:
                        new_sort_col = date_cols[0]
                    elif 'dossier_id' in columns:
                        new_sort_col = 'dossier_id'
                    else:
                        new_sort_col = columns[0]

                    old_sort = sort_match.group(0)
                    new_sort = f"SORT KEY (`{new_sort_col}`)"
                    sql = sql.replace(old_sort, new_sort)
                    self.stats['sort_keys_added'] += 1

            return sql

        # Determine appropriate SORT KEY
        date_cols = [c for c in columns if 'date' in c.lower() or c in ['created_at', 'updated_at']]

        if date_cols:
            sort_key = f"SORT KEY (`{date_cols[0]}`)"
        elif 'dossier_id' in columns:
            sort_key = f"SORT KEY (`dossier_id`)"
        elif columns:
            sort_key = f"SORT KEY (`{columns[0]}`)"
        else:
            return sql

        # Insert SORT KEY before SHARD KEY
        shard_pos = sql.find('SHARD KEY')
        if shard_pos > -1:
            sql = sql[:shard_pos] + f"  {sort_key},\n  " + sql[shard_pos:]
            self.stats['sort_keys_added'] += 1

        return sql

    def add_shard_key(self, sql: str, table_name: str, partition_key: str, columns: List[str], storage_engine: str) -> str:
        """Add SHARD KEY with intelligent column selection."""
        # Check if SHARD KEY already exists
        if re.search(r'SHARD KEY', sql, re.IGNORECASE):
            return sql

        if not columns:
            return sql

        # Determine shard key column
        # Special case: _c* tables (cluster/compression tables) with date column should use date for time-series sharding
        if ('_c' in table_name.lower() and 'date' in columns and
            storage_engine == 'COLUMNSTORE'):
            shard_col = 'date'
        # Otherwise, prefer PRIMARY KEY first column
        else:
            pk_match = re.search(r'PRIMARY KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
            if pk_match:
                pk_cols = [c.strip().strip('`') for c in pk_match.group(1).split(',')]
                shard_col = pk_cols[0]
            elif 'dossier_id' in columns:
                shard_col = 'dossier_id'
            elif partition_key and partition_key in columns:
                shard_col = partition_key
            elif 'id' in columns:
                shard_col = 'id'
            else:
                shard_col = columns[0]

        # Build SHARD KEY definition
        shard_key = f"  SHARD KEY (`{shard_col}`) /* Added for distributed performance */"

        # Find the last PRIMARY KEY or KEY definition
        # Look for the last occurrence of either PRIMARY KEY (...) or KEY `...` (...)
        last_key_pattern = r'(PRIMARY\s+KEY|KEY\s+`[^`]+`)\s*\([^)]+\)'
        matches = list(re.finditer(last_key_pattern, sql, re.IGNORECASE))

        if matches:
            # Get the last match
            last_match = matches[-1]
            insert_pos = last_match.end()

            # Check if there's a comma after this match
            remaining = sql[insert_pos:insert_pos+10]
            has_comma = remaining.lstrip().startswith(',')

            if has_comma:
                # Find the comma and insert after it
                comma_pos = sql.find(',', insert_pos)
                sql = sql[:comma_pos+1] + f"\n{shard_key}\n" + sql[comma_pos+1:]
            else:
                # Add comma and SHARD KEY
                sql = sql[:insert_pos] + f",\n{shard_key}\n" + sql[insert_pos:]

            self.stats['shard_keys_added'] += 1
        else:
            # No KEY definitions found - insert before closing parenthesis
            # Find the last column definition (before ENGINE or closing paren)
            # Look for pattern: column_name type ... followed by ) ENGINE or ) COMMENT
            create_end = re.search(r'\)(?:\s*/\*[^*]*\*/)?(?:\s*--[^\n]*)?\s*(?:ENGINE|DEFAULT\s+CHARSET)', sql, re.IGNORECASE)
            if create_end:
                insert_pos = create_end.start()
                # Find the last non-whitespace character before )
                while insert_pos > 0 and sql[insert_pos-1] in ' \t\n':
                    insert_pos -= 1

                # Add comma and SHARD KEY
                sql = sql[:insert_pos] + f"\n,\n{shard_key}\n" + sql[insert_pos:]
                self.stats['shard_keys_added'] += 1

        return sql

    def add_missing_primary_key(self, sql: str, columns: List[str], table_name: str) -> Tuple[str, bool]:
        """Add PRIMARY KEY to junction tables that don't have one."""
        # Tables that should NOT have PRIMARY KEY added
        exclude_tables = ['sessions']
        if table_name in exclude_tables:
            return sql, False

        # Check if PRIMARY KEY already exists
        if re.search(r'PRIMARY KEY', sql, re.IGNORECASE):
            return sql, False

        # Identify junction table pattern (no id column, multiple _id columns)
        id_cols = [c for c in columns if c.endswith('_id')]

        if not id_cols:
            return sql, False

        # Build PRIMARY KEY from foreign key columns
        if 'model_type' in columns and id_cols:
            id_cols.insert(0, 'model_type')

        pk_cols = id_cols[:3]  # Max 3 columns for PRIMARY KEY
        pk_def = f"  PRIMARY KEY (`{'`, `'.join(pk_cols)}`)"

        # Insert before SHARD KEY or at end of table definition
        shard_match = re.search(r'(,?\s*SHARD KEY)', sql, re.IGNORECASE)
        if shard_match:
            insert_pos = shard_match.start()
            # Ensure proper comma placement
            if sql[insert_pos:insert_pos+1] == ',':
                sql = sql[:insert_pos] + f",\n{pk_def}\n  " + sql[insert_pos+1:]
            else:
                sql = sql[:insert_pos] + f",\n{pk_def}\n  " + sql[insert_pos:]

            self.stats['primary_keys_added'] += 1
            return sql, True
        else:
            # No SHARD KEY yet - insert before closing parenthesis
            # Find last KEY definition, or last column if no KEYs
            last_key_pattern = r'(PRIMARY\s+KEY|KEY\s+`[^`]+`)\s*\([^)]+\)'
            matches = list(re.finditer(last_key_pattern, sql, re.IGNORECASE))

            if matches:
                # Insert after last KEY
                last_match = matches[-1]
                insert_pos = last_match.end()
                sql = sql[:insert_pos] + f",\n{pk_def}" + sql[insert_pos:]
            else:
                # No KEYs found - insert before closing paren
                create_end = re.search(r'\)(?:\s*/\*[^*]*\*/)?(?:\s*--[^\n]*)?\s*(?:ENGINE|DEFAULT\s+CHARSET)', sql, re.IGNORECASE)
                if create_end:
                    insert_pos = create_end.start()
                    while insert_pos > 0 and sql[insert_pos-1] in ' \t\n':
                        insert_pos -= 1
                    sql = sql[:insert_pos] + f",\n{pk_def}\n" + sql[insert_pos:]

            self.stats['primary_keys_added'] += 1
            return sql, True

    def fix_primary_key_shard_key_mismatch(self, sql: str, columns: List[str]) -> str:
        """Fix PRIMARY KEY to include SHARD KEY columns."""
        # Extract PRIMARY KEY columns
        pk_match = re.search(r'PRIMARY KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if not pk_match:
            return sql

        pk_cols = [c.strip().strip('`') for c in pk_match.group(1).split(',')]

        # Validate PRIMARY KEY columns exist
        invalid_pk_cols = [c for c in pk_cols if c not in columns]
        if invalid_pk_cols:
            # Remove invalid columns
            valid_pk_cols = [c for c in pk_cols if c in columns]

            if not valid_pk_cols:
                # Infer from available columns
                id_cols = [c for c in columns if c.endswith('_id')]
                if 'model_type' in columns:
                    id_cols.insert(0, 'model_type')
                valid_pk_cols = id_cols[:3] if id_cols else (['id'] if 'id' in columns else [columns[0]])

            # Replace PRIMARY KEY
            old_pk = pk_match.group(0)
            new_pk = f"PRIMARY KEY (`{'`, `'.join(valid_pk_cols)}`)"
            sql = sql.replace(old_pk, new_pk)
            self.stats['primary_keys_fixed'] += 1
            pk_cols = valid_pk_cols

        # Extract SHARD KEY columns
        shard_match = re.search(r'SHARD KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if not shard_match:
            return sql

        shard_cols = [c.strip().strip('`') for c in shard_match.group(1).split(',')]

        # Check if shard key is subset of primary key
        if not all(sc in pk_cols for sc in shard_cols):
            # Need to fix - add shard key columns to primary key
            new_pk_cols = []

            # Add shard key columns first
            for sc in shard_cols:
                if sc in columns and sc not in new_pk_cols:
                    new_pk_cols.append(sc)

            # Add remaining PK columns
            for pc in pk_cols:
                if pc not in new_pk_cols:
                    new_pk_cols.append(pc)

            # Replace PRIMARY KEY definition
            old_pk = pk_match.group(0)
            new_pk = f"PRIMARY KEY (`{'`, `'.join(new_pk_cols)}`)"
            sql = sql.replace(old_pk, new_pk)
            self.stats['primary_keys_fixed'] += 1

        return sql

    def remove_redundant_keys(self, sql: str) -> str:
        """Remove KEY definitions that duplicate PRIMARY KEY columns."""
        # Extract PRIMARY KEY columns
        pk_match = re.search(r'PRIMARY KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if not pk_match:
            return sql

        pk_cols = [c.strip().strip('`') for c in pk_match.group(1).split(',')]
        pk_cols_set = set(pk_cols)

        # Find all regular KEY definitions
        key_pattern = re.compile(r'(,?\s*KEY\s+`[^`]+`\s*\(([^)]+)\)\s*,?\s*\n)', re.IGNORECASE)
        keys = list(key_pattern.finditer(sql))

        # Remove redundant KEYs in reverse order
        for match in reversed(keys):
            key_cols_str = match.group(2)
            key_cols = [c.strip().strip('`') for c in key_cols_str.split(',')]
            key_cols_set = set(key_cols)

            # Check if this KEY is a subset of PRIMARY KEY
            if key_cols_set.issubset(pk_cols_set):
                start = match.start()
                end = match.end()
                sql = sql[:start] + sql[end:]
                self.stats['redundant_keys_removed'] += 1

        return sql

    def fix_formatting(self, sql: str) -> str:
        """Fix formatting issues like KEY on same line as column."""
        # Fix: DEFAULT '...'  KEY `...`
        pattern = re.compile(r"(DEFAULT '[^']+')(\s+)(KEY\s+`)", re.IGNORECASE)
        sql = pattern.sub(r"\1,\n  \3", sql)

        # Fix: DEFAULT '...'  PRIMARY KEY
        pattern = re.compile(r"(DEFAULT '[^']+')(\s+)(PRIMARY KEY)", re.IGNORECASE)
        sql = pattern.sub(r"\1,\n  \3", sql)

        # Fix: DEFAULT ...  PRIMARY KEY (without quotes)
        pattern = re.compile(r"(DEFAULT\s+\d+)(\s+)(PRIMARY KEY)", re.IGNORECASE)
        sql = pattern.sub(r"\1,\n  \3", sql)

        # Fix: NULL  PRIMARY KEY
        pattern = re.compile(r"(NULL)(\s+)(PRIMARY KEY)", re.IGNORECASE)
        sql = pattern.sub(r"\1,\n  \3", sql)

        # Fix: NOT NULL  PRIMARY KEY
        pattern = re.compile(r"(NOT\s+NULL)(\s+)(PRIMARY KEY)", re.IGNORECASE)
        sql = pattern.sub(r"\1,\n  \3", sql)

        # Remove duplicate "Original partitioning" comments
        sql = re.sub(
            r'(--   - Original partitioning converted to shard keys\s*\n)+',
            '--   - Original partitioning converted to shard keys\n',
            sql
        )

        return sql

    def convert_storage_engine(self, sql: str, table_name: str, storage_engine: str) -> str:
        """Convert ENGINE=InnoDB to ROWSTORE or COLUMNSTORE."""
        # Replace ENGINE=InnoDB with comment
        sql = re.sub(
            r'ENGINE\s*=\s*InnoDB',
            f'/* ENGINE=InnoDB */ -- Converted to {storage_engine}',
            sql,
            flags=re.IGNORECASE
        )

        # Add storage engine keyword before DEFAULT CHARSET or AUTO_INCREMENT
        # The pattern handles: ) /* comment */ -- comment AUTO_INCREMENT or DEFAULT CHARSET
        sql = re.sub(
            r'\)(\s*/\*[^*]*\*/\s*--[^A-Z]*(Converted to \w+)\s+)(AUTO_INCREMENT|DEFAULT\s+CHARSET)',
            rf') \1{storage_engine} \3',
            sql,
            flags=re.IGNORECASE
        )

        return sql

    def add_migration_header(self, original_filename: str) -> str:
        """Generate migration header with metadata."""
        return f"""-- SingleStore DDL Migration (Production Version)
-- Source: {original_filename}
-- Migrated from MySQL to SingleStore
-- Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}
--
-- Migration Notes:
--   - Foreign keys removed (SingleStore reference-only)
--   - UNIQUE constraints removed (SingleStore limitation)
--   - Storage engine optimized based on usage pattern
--   - Shard keys added for distributed performance
--   - PRIMARY KEY/SHARD KEY validated and fixed
--   - Original MySQL partitioning converted to shard keys
--   - Redundant indexes removed

SET NAMES binary;
SET FOREIGN_KEY_CHECKS=0;

SET TIME_ZONE='+00:00' ;
"""

    def migrate_file(self, source_file: Path) -> bool:
        """Migrate a single DDL file with all fixes applied."""
        try:
            with open(source_file, 'r', encoding='utf-8') as f:
                sql = f.read()

            # Skip if not a CREATE TABLE statement
            if 'CREATE TABLE' not in sql.upper():
                return False

            # Extract table name
            table_match = re.search(r'CREATE TABLE\s+`?([^`\s]+)`?', sql, re.IGNORECASE)
            if not table_match:
                return False

            table_name = table_match.group(1)

            # Step 1: Extract partition key before removing partitions
            partition_key, _ = self.extract_partition_key(sql)

            # Step 2: Remove MySQL-specific features
            sql = self.remove_partitioning(sql)
            sql = self.remove_foreign_keys(sql)

            # Step 3: Extract columns (needed before removing unique keys)
            columns = self.extract_columns(sql)

            # Step 4: Remove unique keys (now with columns and table_name parameters)
            sql = self.remove_unique_keys(sql, columns, table_name)
            if not columns:
                print(f"⚠️  Could not extract columns from {table_name}")
                return False

            # Step 5: Add tenant column to PRIMARY KEY for multi-tenant tables
            sql = self.add_tenant_column_to_primary_key(sql, columns, table_name)

            # Step 6: Determine storage engine
            storage_engine = self.determine_storage_engine(table_name, sql)

            # Step 7: Add missing PRIMARY KEY (for junction tables)
            sql, pk_added = self.add_missing_primary_key(sql, columns, table_name)

            # Step 8: Fix PRIMARY KEY/SHARD KEY mismatches
            sql = self.fix_primary_key_shard_key_mismatch(sql, columns)

            # Step 9: Remove redundant KEYs (before adding SHARD KEY)
            sql = self.remove_redundant_keys(sql)

            # Step 10: Add SHARD KEY if missing (now with storage_engine parameter)
            sql = self.add_shard_key(sql, table_name, partition_key, columns, storage_engine)

            # Step 11: Add SORT KEY for COLUMNSTORE tables
            sql = self.add_sort_key(sql, columns, storage_engine)

            # Step 12: Convert storage engine
            sql = self.convert_storage_engine(sql, table_name, storage_engine)

            # Step 13: Fix formatting
            sql = self.fix_formatting(sql)

            # Step 14: Add migration header
            header = self.add_migration_header(source_file.name)

            # Remove old header and MySQL comments if present
            sql = re.sub(r'^--.*?(?=SET NAMES)', '', sql, flags=re.DOTALL)
            # Remove MySQL-specific comments
            sql = re.sub(r'/\*!40\d{3}[^*]*\*/;?\s*\n', '', sql)
            sql = header + sql.lstrip()

            # Write to output directory
            output_file = self.output_dir / source_file.name
            with open(output_file, 'w', encoding='utf-8') as f:
                f.write(sql)

            self.stats['files_processed'] += 1
            return True

        except Exception as e:
            print(f"❌ Error processing {source_file.name}: {e}")
            return False

    def migrate_all(self):
        """Migrate all DDL files from source to output directory."""
        print(f"{'='*80}")
        print(f"SingleStore Migration Script - Production Version")
        print(f"{'='*80}\n")

        print(f"Source Directory:  {self.source_dir}")
        print(f"Output Directory:  {self.output_dir}\n")

        # Get all SQL files
        sql_files = sorted(self.source_dir.glob("*.sql"))

        if not sql_files:
            print(f"❌ No SQL files found in {self.source_dir}")
            return

        print(f"Found {len(sql_files)} SQL files to migrate\n")
        print(f"{'='*80}\n")

        success_count = 0
        failed_files = []

        for i, sql_file in enumerate(sql_files, 1):
            print(f"[{i}/{len(sql_files)}] Processing {sql_file.name}...", end=' ')

            if self.migrate_file(sql_file):
                print("✓")
                success_count += 1
            else:
                print("✗")
                failed_files.append(sql_file.name)

        # Print summary
        print(f"\n{'='*80}")
        print(f"MIGRATION SUMMARY")
        print(f"{'='*80}\n")

        print(f"Files Processed:           {self.stats['files_processed']}")
        print(f"Files Succeeded:           {success_count}")
        print(f"Files Failed:              {len(failed_files)}")
        print(f"\nTransformations Applied:")
        print(f"  Partitions Removed:      {self.stats['partitions_removed']}")
        print(f"  Foreign Keys Removed:    {self.stats['foreign_keys_removed']}")
        print(f"  UNIQUE Keys Removed:     {self.stats['unique_keys_removed']}")
        print(f"  Shard Keys Added:        {self.stats['shard_keys_added']}")
        print(f"  SORT Keys Added:         {self.stats['sort_keys_added']}")
        print(f"  PRIMARY Keys Added:      {self.stats['primary_keys_added']}")
        print(f"  PRIMARY Keys Fixed:      {self.stats['primary_keys_fixed']}")
        print(f"  Redundant Keys Removed:  {self.stats['redundant_keys_removed']}")
        print(f"\nStorage Engines:")
        print(f"  COLUMNSTORE Tables:      {self.stats['columnstore_tables']}")
        print(f"  ROWSTORE Tables:         {self.stats['rowstore_tables']}")

        if failed_files:
            print(f"\n⚠️  Failed Files:")
            for filename in failed_files:
                print(f"  - {filename}")

        print(f"\n{'='*80}")
        print(f"✅ Migration complete! Files written to: {self.output_dir}")
        print(f"{'='*80}\n")


def main():
    """Main entry point."""
    # Configure paths
    source_dir = "/Users/npayares/benchmarking/mysql_bright_analytics/DDL"
    output_dir = "/Users/npayares/benchmarking/singlestore_bright_analytics/DDL/production"

    # Run migration
    migrator = FinalSingleStoreMigration(source_dir, output_dir)
    migrator.migrate_all()


if __name__ == "__main__":
    main()
