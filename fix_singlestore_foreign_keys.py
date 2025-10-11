#!/usr/bin/env python3
"""
Fix SingleStore DDL Files - Remove Unsupported Features

Fixes:
1. Remove ON UPDATE CASCADE/SET NULL from foreign keys
2. Remove ON DELETE CASCADE/SET NULL from foreign keys
3. Remove multiple UNIQUE indexes on COLUMNSTORE tables
4. Fix UNIQUE keys to include shard key columns
"""

import re
from pathlib import Path
from typing import Dict, List, Tuple

class SingleStoreFixer:
    """Fix SingleStore DDL files."""

    def __init__(self):
        self.stats = {
            'files_processed': 0,
            'fk_cascade_removed': 0,
            'unique_indexes_removed': 0,
            'unique_keys_fixed': 0,
        }

    def fix_all_ddl_files(self, ddl_dir: Path):
        """Fix all DDL files in directory."""
        ddl_files = sorted(ddl_dir.glob('*.sql'))

        # Skip database creation file
        ddl_files = [f for f in ddl_files if 'schema-create.sql' not in f.name]

        print(f"\n🔧 Fixing {len(ddl_files)} DDL files...")
        print("=" * 100)

        for ddl_file in ddl_files:
            self._fix_ddl_file(ddl_file)
            self.stats['files_processed'] += 1

        print("\n" + "=" * 100)
        print("📊 FIX SUMMARY")
        print("=" * 100)
        print(f"  Files Processed:         {self.stats['files_processed']}")
        print(f"  FK CASCADE Removed:      {self.stats['fk_cascade_removed']}")
        print(f"  UNIQUE Indexes Removed:  {self.stats['unique_indexes_removed']}")
        print(f"  Shard Keys Fixed:        {self.stats['unique_keys_fixed']}")
        print()

    def _fix_ddl_file(self, file_path: Path):
        """Fix a single DDL file."""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                sql = f.read()

            original_sql = sql

            # 1. Remove CASCADE/SET NULL from foreign keys
            sql = self._remove_fk_actions(sql)

            # 2. Remove ALL UNIQUE indexes
            sql = self._fix_unique_indexes(sql)

            # 3. Fix shard key mismatches
            sql = self._fix_shard_key_mismatches(sql, file_path)

            # 4. Clean up leftover commas and FK comments
            sql = self._cleanup_sql(sql)

            # Only write if changed
            if sql != original_sql:
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(sql)
                print(f"✓ Fixed: {file_path.name}")

        except Exception as e:
            print(f"✗ Error fixing {file_path.name}: {e}")

    def _remove_fk_actions(self, sql: str) -> str:
        """Remove ALL foreign key constraints (SingleStore doesn't support them)."""
        original = sql

        # Pattern to match entire CONSTRAINT ... FOREIGN KEY lines
        # Matches: CONSTRAINT `fk_name` FOREIGN KEY (`col`) REFERENCES `table` (`col`) [actions],
        fk_pattern = re.compile(
            r',?\s*CONSTRAINT\s+`[^`]+`\s+FOREIGN KEY\s*\([^)]+\)\s+REFERENCES\s+`[^`]+`\s*\([^)]+\)(?:\s+ON\s+(?:DELETE|UPDATE)\s+(?:CASCADE|SET NULL|NO ACTION|RESTRICT))*',
            re.IGNORECASE | re.MULTILINE
        )

        matches = list(fk_pattern.finditer(sql))
        if matches:
            # Remove from end to start to preserve positions
            for match in reversed(matches):
                sql = sql[:match.start()] + sql[match.end():]
                self.stats['fk_cascade_removed'] += 1

        return sql

    def _fix_unique_indexes(self, sql: str) -> str:
        """Remove ALL UNIQUE indexes from all tables (SingleStore limitation)."""
        # Remove ALL UNIQUE KEY constraints from ALL tables (not just COLUMNSTORE)
        # Pattern: UNIQUE KEY `name` (columns),
        unique_pattern = re.compile(
            r',?\s*UNIQUE KEY\s+`[^`]+`\s*\([^)]+\)',
            re.IGNORECASE | re.MULTILINE
        )

        matches = list(unique_pattern.finditer(sql))
        if matches:
            # Remove from end to start to preserve positions
            for match in reversed(matches):
                sql = sql[:match.start()] + sql[match.end():]
                self.stats['unique_indexes_removed'] += 1

        return sql

    def _fix_shard_key_mismatches(self, sql: str, file_path: Path) -> str:
        """Fix shard keys that reference non-existent columns."""
        # Extract current shard key
        shard_match = re.search(r'SHARD KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if not shard_match:
            return sql

        shard_cols = [c.strip().strip('`') for c in shard_match.group(1).split(',')]

        # Extract all column names from CREATE TABLE
        # Pattern: `column_name` type ...
        column_pattern = re.compile(r'`([^`]+)`\s+(?:bigint|int|varchar|decimal|tinyint|timestamp|text|date|datetime|double|float|enum|set|char|blob)', re.IGNORECASE)
        columns = set()

        # Find the CREATE TABLE section
        create_match = re.search(r'CREATE TABLE.*?\((.*?)\)\s*(?:/\*.*?\*/)?\s*(?:ROW|COLUMN)?STORE', sql, re.IGNORECASE | re.DOTALL)
        if create_match:
            table_def = create_match.group(1)
            for match in column_pattern.finditer(table_def):
                columns.add(match.group(1))

        # Check if shard key columns exist
        missing_cols = [col for col in shard_cols if col not in columns]

        if missing_cols:
            # Need to fix shard key
            # Strategy: Use first column of primary key, or 'id' if it exists

            # Try to extract primary key
            pk_match = re.search(r'PRIMARY KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
            if pk_match:
                pk_cols = [c.strip().strip('`') for c in pk_match.group(1).split(',')]
                new_shard_key = pk_cols[0]
            elif 'id' in columns:
                new_shard_key = 'id'
            elif 'company_id' in columns:
                new_shard_key = 'company_id'
            else:
                # Use first column as last resort
                new_shard_key = list(columns)[0] if columns else 'id'

            # Replace shard key
            old_shard = shard_match.group(0)
            new_shard = f"SHARD KEY (`{new_shard_key}`)"
            sql = sql.replace(old_shard, new_shard)
            self.stats['unique_keys_fixed'] += 1

        return sql

    def _cleanup_sql(self, sql: str) -> str:
        """Clean up leftover commas and comments after FK removal."""
        # Remove "/* Reference only - not enforced */" comments
        sql = re.sub(r',?\s*/\*\s*Reference only - not enforced\s*\*/\s*', '', sql, flags=re.IGNORECASE)

        # Remove multiple consecutive commas (with optional whitespace between)
        sql = re.sub(r',(\s*,)+', ',', sql)

        # Remove comma followed by closing parenthesis (with optional whitespace)
        sql = re.sub(r',\s*\)', ')', sql)

        # Remove comma at start of line after opening parenthesis
        sql = re.sub(r'\(\s*,', '(', sql)

        return sql


def main():
    """Main execution."""
    print("=" * 100)
    print("🔧 SINGLESTORE DDL FIXER - REMOVE UNSUPPORTED FEATURES")
    print("=" * 100)

    ddl_dir = Path(__file__).parent / 'singlestore_bright_analytics' / 'DDL' / 'compatibility'

    if not ddl_dir.exists():
        print(f"❌ DDL directory not found: {ddl_dir}")
        return

    fixer = SingleStoreFixer()
    fixer.fix_all_ddl_files(ddl_dir)

    print("✅ Fix completed!")
    print("\nNext steps:")
    print("  1. Review the changes in the DDL files")
    print("  2. Run deployment: uv run python deploy_bright_analytics_to_singlestore.py")
    print()


if __name__ == '__main__':
    main()
