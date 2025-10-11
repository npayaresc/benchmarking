#!/usr/bin/env python3
"""
Fix Remaining 42 Tables - Advanced Fixes

Fixes:
1. Remove non-existent columns from PRIMARY KEY
2. Add missing PRIMARY KEYs for junction tables
3. Fix shard keys to use actual existing columns
4. Remove duplicate indexes causing "Multiple HASH indices" errors
"""

import re
from pathlib import Path

class AdvancedFixer:
    """Fix remaining problematic tables."""

    def __init__(self):
        self.stats = {
            'files_processed': 0,
            'primary_keys_fixed': 0,
            'primary_keys_added': 0,
            'shard_keys_fixed': 0,
            'duplicate_indexes_removed': 0,
        }

    def fix_all_ddl_files(self, ddl_dir: Path):
        """Fix all DDL files in directory."""
        ddl_files = sorted(ddl_dir.glob('*.sql'))
        ddl_files = [f for f in ddl_files if 'schema-create.sql' not in f.name]

        print(f"\n🔧 Fixing remaining {len(ddl_files)} DDL files...")
        print("=" * 100)

        for ddl_file in ddl_files:
            if self._fix_ddl_file(ddl_file):
                self.stats['files_processed'] += 1

        print("\n" + "=" * 100)
        print("📊 FIX SUMMARY")
        print("=" * 100)
        print(f"  Files Modified:          {self.stats['files_processed']}")
        print(f"  Primary Keys Fixed:      {self.stats['primary_keys_fixed']}")
        print(f"  Primary Keys Added:      {self.stats['primary_keys_added']}")
        print(f"  Shard Keys Fixed:        {self.stats['shard_keys_fixed']}")
        print(f"  Duplicate Indexes:       {self.stats['duplicate_indexes_removed']}")
        print()

    def _fix_ddl_file(self, file_path: Path) -> bool:
        """Fix a single DDL file."""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                sql = f.read()

            original_sql = sql

            # 1. Extract actual columns
            columns = self._extract_columns(sql)
            if not columns:
                return False

            # 2. Fix PRIMARY KEY to remove non-existent columns
            sql = self._fix_primary_key(sql, columns)

            # 3. Add missing PRIMARY KEY for junction tables
            sql = self._add_missing_primary_key(sql, columns)

            # 4. Fix SHARD KEY to use actual columns
            sql = self._fix_shard_key(sql, columns)

            # 5. Remove duplicate indexes
            sql = self._remove_duplicate_indexes(sql)

            # Only write if changed
            if sql != original_sql:
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(sql)
                print(f"✓ Fixed: {file_path.name}")
                return True

        except Exception as e:
            print(f"✗ Error fixing {file_path.name}: {e}")

        return False

    def _extract_columns(self, sql: str) -> set:
        """Extract all column names from CREATE TABLE."""
        column_pattern = re.compile(
            r'`([^`]+)`\s+(?:bigint|int|varchar|decimal|tinyint|timestamp|text|date|datetime|double|float|enum|set|char|blob|smallint)',
            re.IGNORECASE
        )

        columns = set()
        create_match = re.search(r'CREATE TABLE.*?\((.*?)\)(?:\s*/\*.*?\*/)?\s*(?:ROW|COLUMN)?STORE', sql, re.IGNORECASE | re.DOTALL)
        if create_match:
            table_def = create_match.group(1)
            for match in column_pattern.finditer(table_def):
                columns.add(match.group(1))

        return columns

    def _fix_primary_key(self, sql: str, columns: set) -> str:
        """Fix PRIMARY KEY to only include existing columns."""
        pk_match = re.search(r'PRIMARY KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if not pk_match:
            return sql

        pk_cols_str = pk_match.group(1)
        pk_cols = [c.strip().strip('`') for c in pk_cols_str.split(',')]

        # Filter to only existing columns
        valid_pk_cols = [c for c in pk_cols if c in columns]

        if len(valid_pk_cols) != len(pk_cols):
            # Some columns don't exist, fix it
            if valid_pk_cols:
                new_pk = f"PRIMARY KEY (`{'`, `'.join(valid_pk_cols)}`)"
                sql = sql.replace(pk_match.group(0), new_pk)
                self.stats['primary_keys_fixed'] += 1
            else:
                # No valid columns, remove PRIMARY KEY entirely
                sql = sql.replace(pk_match.group(0), '')
                self.stats['primary_keys_fixed'] += 1

        return sql

    def _add_missing_primary_key(self, sql: str, columns: set) -> str:
        """Add missing PRIMARY KEY for junction tables."""
        # Check if PRIMARY KEY exists
        if re.search(r'PRIMARY KEY', sql, re.IGNORECASE):
            return sql

        # This is likely a junction table, try to infer primary key
        # Common patterns: model_id, calendar_id, dimension_id, etc.
        potential_pk_cols = []

        # Look for foreign key-like columns, prioritize them
        id_cols = []
        other_cols = []

        for col in sorted(columns):
            if col.endswith('_id'):
                id_cols.append(col)
            elif col in ['model_type']:
                other_cols.append(col)

        # Build PK from id columns first, then add model_type if needed
        potential_pk_cols = id_cols[:3]  # Max 3 id columns
        if 'model_type' in columns and len(potential_pk_cols) < 3:
            potential_pk_cols.insert(0, 'model_type')  # model_type usually comes first

        if len(potential_pk_cols) >= 1:  # At least 1 column for PK
            # Add PRIMARY KEY before SHARD KEY or at end of column definitions
            pk_def = f"PRIMARY KEY (`{'`, `'.join(potential_pk_cols)}`)"

            # Find where to insert - look for last KEY definition or SHARD KEY
            last_key_match = None
            for match in re.finditer(r'KEY\s+`[^`]+`[^,\n]*', sql, re.IGNORECASE):
                last_key_match = match

            if last_key_match:
                # Insert after last KEY definition
                insert_pos = last_key_match.end()
                sql = sql[:insert_pos] + ',\n  ' + pk_def + sql[insert_pos:]
            else:
                # Insert before SHARD KEY or before closing parenthesis
                shard_match = re.search(r',?\s*SHARD KEY', sql, re.IGNORECASE)
                if shard_match:
                    insert_pos = shard_match.start()
                    sql = sql[:insert_pos] + ',\n  ' + pk_def + '\n' + sql[insert_pos:]
                else:
                    # Insert before closing parenthesis
                    close_match = re.search(r'\)\s*(?:/\*.*?\*/)?\s*(?:ROW|COLUMN)?STORE', sql, re.IGNORECASE)
                    if close_match:
                        insert_pos = close_match.start()
                        sql = sql[:insert_pos] + ',\n  ' + pk_def + '\n' + sql[insert_pos:]

            self.stats['primary_keys_added'] += 1

        return sql

    def _fix_shard_key(self, sql: str, columns: set) -> str:
        """Fix SHARD KEY to use existing columns."""
        shard_match = re.search(r'SHARD KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if not shard_match:
            return sql

        shard_cols = [c.strip().strip('`') for c in shard_match.group(1).split(',')]

        # Check if shard key columns exist
        missing = [c for c in shard_cols if c not in columns]

        if missing:
            # Try to find replacement from PRIMARY KEY
            pk_match = re.search(r'PRIMARY KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
            if pk_match:
                pk_cols = [c.strip().strip('`') for c in pk_match.group(1).split(',')]
                new_shard_col = pk_cols[0]
            elif 'id' in columns:
                new_shard_col = 'id'
            elif 'company_id' in columns:
                new_shard_col = 'company_id'
            else:
                # Use first column
                new_shard_col = sorted(columns)[0]

            # Replace shard key
            old_shard = shard_match.group(0)
            new_shard = f"SHARD KEY (`{new_shard_col}`)"
            sql = sql.replace(old_shard, new_shard)
            self.stats['shard_keys_fixed'] += 1

        return sql

    def _remove_duplicate_indexes(self, sql: str) -> str:
        """Remove duplicate KEY definitions on same columns."""
        # Find all KEY definitions
        key_pattern = re.compile(r'KEY\s+`([^`]+)`\s*\(([^)]+)\)', re.IGNORECASE)
        keys = list(key_pattern.finditer(sql))

        # Track column signatures
        seen_signatures = {}
        duplicates = []

        for match in keys:
            key_name = match.group(1)
            key_cols = match.group(2).strip()

            # Normalize column list
            cols_normalized = ','.join(sorted([c.strip().strip('`') for c in key_cols.split(',')]))

            if cols_normalized in seen_signatures:
                # Duplicate found
                duplicates.append(match)
                self.stats['duplicate_indexes_removed'] += 1
            else:
                seen_signatures[cols_normalized] = key_name

        # Remove duplicates (from end to preserve positions)
        for match in reversed(duplicates):
            # Remove the line including comma
            start = match.start()
            # Look backwards for comma or newline
            while start > 0 and sql[start-1] not in '\n':
                start -= 1

            end = match.end()
            # Look forward for comma or newline
            while end < len(sql) and sql[end] not in ',\n':
                end += 1
            if end < len(sql) and sql[end] == ',':
                end += 1

            sql = sql[:start] + sql[end:]

        return sql


def main():
    """Main execution."""
    print("=" * 100)
    print("🔧 ADVANCED SINGLESTORE DDL FIXER - FIX REMAINING TABLES")
    print("=" * 100)

    ddl_dir = Path(__file__).parent / 'singlestore_bright_analytics' / 'DDL' / 'compatibility'

    if not ddl_dir.exists():
        print(f"❌ DDL directory not found: {ddl_dir}")
        return

    fixer = AdvancedFixer()
    fixer.fix_all_ddl_files(ddl_dir)

    print("✅ Fix completed!")
    print("\nNext steps:")
    print("  1. Run deployment: uv run python deploy_bright_analytics_to_singlestore.py")
    print()


if __name__ == '__main__':
    main()
