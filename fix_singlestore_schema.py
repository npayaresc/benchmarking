#!/usr/bin/env python3
"""
Automated SingleStore Schema Fixer

Fixes critical issues found in schema validation:
1. Ensures shard key is subset of primary key
2. Adds sort keys to all COLUMNSTORE tables
3. Optimizes multi-tenant isolation
"""

import re
import sys
from pathlib import Path
from typing import Tuple, Optional, List


class SchemaFixer:
    """Automatically fix SingleStore schema issues."""

    def __init__(self):
        self.stats = {
            'files_processed': 0,
            'primary_keys_fixed': 0,
            'sort_keys_added': 0,
            'errors': 0,
        }

    def fix_file(self, file_path: Path) -> bool:
        """Fix a single SQL file."""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                sql = f.read()

            # Skip database creation file
            if 'CREATE DATABASE' in sql:
                return True

            original_sql = sql

            # Extract key information
            table_name = self._extract_table_name(sql)
            if not table_name:
                return True

            storage_engine = self._extract_storage_engine(sql)
            primary_key = self._extract_primary_key(sql)
            shard_key = self._extract_shard_key(sql)
            sort_key = self._extract_sort_key(sql)

            # Fix 0: Add missing shard key
            if not shard_key:
                # Use first PK column, or first unique key column if no PK
                if primary_key:
                    shard_key_col = primary_key[0]
                    sql = self._add_shard_key(sql, [shard_key_col])
                    self.stats['primary_keys_fixed'] += 1
                    print(f"  ✓ Added SHARD KEY: {table_name} - SHARD KEY (`{shard_key_col}`)")
                    shard_key = [shard_key_col]  # Update for subsequent checks
                else:
                    # No PK, try to find first UNIQUE KEY
                    unique_key = self._extract_first_unique_key(sql)
                    if unique_key:
                        shard_key_col = unique_key[0]
                        sql = self._add_shard_key(sql, [shard_key_col])
                        self.stats['primary_keys_fixed'] += 1
                        print(f"  ✓ Added SHARD KEY: {table_name} - SHARD KEY (`{shard_key_col}`) [from UNIQUE KEY]")
                        shard_key = [shard_key_col]

            # Fix 1: Ensure shard key is subset of primary key
            if shard_key and primary_key:
                pk_cols = [c.strip() for c in primary_key]
                shard_cols = [c.strip() for c in shard_key]

                # Check if shard key is NOT a subset of primary key
                if not all(sc in pk_cols for sc in shard_cols):
                    sql = self._fix_primary_key(sql, pk_cols, shard_cols)
                    self.stats['primary_keys_fixed'] += 1
                    print(f"  ✓ Fixed PK: {table_name} - Added {shard_cols} to PRIMARY KEY")

            # Fix 2: Add sort key to COLUMNSTORE tables
            if storage_engine == 'COLUMNSTORE' and not sort_key:
                sql = self._add_sort_key(sql, table_name, shard_key, primary_key)
                self.stats['sort_keys_added'] += 1
                print(f"  ✓ Added SORT KEY: {table_name}")

            # Write back if changed
            if sql != original_sql:
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(sql)
                self.stats['files_processed'] += 1

            return True

        except Exception as e:
            print(f"  ✗ Error fixing {file_path.name}: {e}")
            self.stats['errors'] += 1
            return False

    def _extract_table_name(self, sql: str) -> Optional[str]:
        """Extract table name from CREATE TABLE statement."""
        match = re.search(r'CREATE TABLE `([^`]+)`', sql, re.IGNORECASE)
        return match.group(1) if match else None

    def _extract_storage_engine(self, sql: str) -> Optional[str]:
        """Extract storage engine type."""
        if 'COLUMNSTORE' in sql:
            return 'COLUMNSTORE'
        elif 'ROWSTORE' in sql:
            return 'ROWSTORE'
        return None

    def _extract_primary_key(self, sql: str) -> Optional[List[str]]:
        """Extract primary key columns."""
        match = re.search(r'PRIMARY KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if match:
            return [c.strip().strip('`') for c in match.group(1).split(',')]
        return None

    def _extract_shard_key(self, sql: str) -> Optional[List[str]]:
        """Extract shard key columns."""
        match = re.search(r'SHARD KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if match:
            return [c.strip().strip('`') for c in match.group(1).split(',')]
        return None

    def _extract_sort_key(self, sql: str) -> Optional[List[str]]:
        """Extract sort key columns."""
        match = re.search(r'SORT KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if match:
            return [c.strip().strip('`') for c in match.group(1).split(',')]
        return None

    def _extract_first_unique_key(self, sql: str) -> Optional[List[str]]:
        """Extract first unique key columns."""
        match = re.search(r'UNIQUE KEY\s+`[^`]+`\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if match:
            return [c.strip().strip('`') for c in match.group(1).split(',')]
        return None

    def _add_shard_key(self, sql: str, shard_cols: List[str]) -> str:
        """Add explicit shard key to table."""
        shard_key_def = f"SHARD KEY (`{'`, `'.join(shard_cols)}`) /* Added for distributed performance */"

        # Insert before closing paren of CREATE TABLE
        pattern = r'(\)\s*)(ENGINE=|/\*\s*ENGINE=|ROWSTORE|COLUMNSTORE)'
        replacement = f',\n  {shard_key_def}\n\\1\\2'
        sql = re.sub(pattern, replacement, sql, count=1)

        return sql

    def _fix_primary_key(self, sql: str, pk_cols: List[str], shard_cols: List[str]) -> str:
        """Fix primary key to include shard key columns."""
        # Strategy: Put shard key first, then other PK columns
        # This optimizes for partition pruning in queries

        # Build new PK column list
        new_pk_cols = []

        # Add shard key columns first
        for sc in shard_cols:
            if sc not in new_pk_cols:
                new_pk_cols.append(sc)

        # Add remaining PK columns
        for pc in pk_cols:
            if pc not in new_pk_cols:
                new_pk_cols.append(pc)

        # Format as SQL
        old_pk_def = re.search(r'(PRIMARY KEY\s*\([^)]+\))', sql, re.IGNORECASE)
        if old_pk_def:
            new_pk_def = f"PRIMARY KEY (`{'`, `'.join(new_pk_cols)}`)"
            sql = sql.replace(old_pk_def.group(1), new_pk_def)

        return sql

    def _add_sort_key(self, sql: str, table_name: str,
                      shard_key: Optional[List[str]],
                      primary_key: Optional[List[str]]) -> str:
        """Add appropriate sort key to COLUMNSTORE table."""
        # Determine best sort key based on table structure and naming

        sort_key_cols = []

        # Check for time-series columns
        time_cols = ['date', 'created_at', 'updated_at', 'timestamp']
        has_time = any(f'`{tc}`' in sql for tc in time_cols)

        # Strategy for sort key selection:
        # 1. For time-series data: (tenant_id, time_column) or (time_column)
        # 2. For aggregated data (_c* tables): same as shard key
        # 3. For fact tables (*_lines): (tenant_id, date/id)
        # 4. Default: same as shard key

        if '_c' in table_name and 'date' in sql:
            # Compressed/aggregated table with date
            sort_key_cols = ['date']
        elif any(f'`{tc}`' in sql for tc in time_cols):
            # Has time column - use for sort key
            time_col = next(tc for tc in time_cols if f'`{tc}`' in sql)
            if shard_key and len(shard_key) == 1:
                # Multi-tenant with time series: (tenant_id, time)
                sort_key_cols = [shard_key[0], time_col]
            else:
                sort_key_cols = [time_col]
        elif shard_key:
            # Use shard key as sort key (good for compression)
            sort_key_cols = shard_key
        elif primary_key:
            # Fall back to first PK column
            sort_key_cols = [primary_key[0]]
        else:
            # Can't determine - skip
            return sql

        # Add SORT KEY before SHARD KEY
        sort_key_def = f"SORT KEY (`{'`, `'.join(sort_key_cols)}`)"

        # Find insertion point (before SHARD KEY or before closing paren)
        if 'SHARD KEY' in sql:
            # Insert before SHARD KEY
            sql = re.sub(
                r'(\s*,?\s*SHARD KEY)',
                f',\n  {sort_key_def}\n\\1',
                sql,
                count=1
            )
        else:
            # Insert before closing paren of CREATE TABLE
            pattern = r'(\)\s*)(ENGINE=|/\*\s*ENGINE=|ROWSTORE|COLUMNSTORE)'
            replacement = f',\n  {sort_key_def}\n\\1\\2'
            sql = re.sub(pattern, replacement, sql, count=1)

        return sql

    def print_stats(self):
        """Print fix statistics."""
        print("\n" + "=" * 80)
        print("SCHEMA FIX SUMMARY")
        print("=" * 80)
        print(f"\n  Files Processed:          {self.stats['files_processed']}")
        print(f"  Primary Keys Fixed:       {self.stats['primary_keys_fixed']}")
        print(f"  Sort Keys Added:          {self.stats['sort_keys_added']}")
        print(f"  Errors:                   {self.stats['errors']}")
        print()


def main():
    """Main fix workflow."""
    base_dir = Path(__file__).parent
    schema_dir = base_dir / 'singlestore_bright_analytics' / 'DDL' / 'compatibility'

    if not schema_dir.exists():
        print(f"Error: Schema directory not found: {schema_dir}")
        sys.exit(1)

    print("🔧 SingleStore Schema Fixer")
    print("=" * 80)
    print("\nFixing critical issues:")
    print("  1. Ensuring shard key is subset of primary key")
    print("  2. Adding sort keys to COLUMNSTORE tables")
    print("\n" + "=" * 80 + "\n")

    fixer = SchemaFixer()
    sql_files = sorted(schema_dir.glob('*.sql'))

    for sql_file in sql_files:
        fixer.fix_file(sql_file)

    fixer.print_stats()

    if fixer.stats['errors'] == 0:
        print("✅ All schemas fixed successfully!")
    else:
        print(f"⚠️  Completed with {fixer.stats['errors']} errors")


if __name__ == '__main__':
    main()
