#!/usr/bin/env python3
"""
MySQL to SingleStore DDL Migration Script

Converts BrightAnalytics MySQL schema to SingleStore-compatible DDL.
Creates a compatibility version that preserves as much MySQL behavior as possible.

Key conversions:
- Removes MySQL-specific comments and directives
- Converts partitioning to shard keys
- Marks foreign keys as reference-only
- Chooses appropriate storage engine (ROWSTORE/COLUMNSTORE)
- Adjusts character sets
- Handles AUTO_INCREMENT for distributed systems
"""

import os
import re
import sys
from pathlib import Path
from typing import Dict, List, Tuple


class MySQLToSingleStoreConverter:
    """Converts MySQL DDL to SingleStore-compatible DDL."""

    # Tables that should use COLUMNSTORE (analytical/aggregated tables)
    COLUMNSTORE_PATTERNS = [
        '_c\\d+$',  # Compressed tables like transaction_lines_c1
        'lines$',   # Fact tables like budget_lines, aging_lines
        'actuals$',
        'metrics',
        'history',
        'statistics',
        'aggregat',
    ]

    # Dimension tables that should use ROWSTORE
    ROWSTORE_PATTERNS = [
        '^accounts$',
        '^companies$',
        '^users$',
        '^dossiers$',
        '^data_sources$',
        'groups$',
        'types$',
        'statuses$',
        'categories$',
    ]

    def __init__(self):
        self.conversion_stats = {
            'total_files': 0,
            'converted_files': 0,
            'errors': 0,
            'partitions_converted': 0,
            'foreign_keys_marked': 0,
            'columnstore_tables': 0,
            'rowstore_tables': 0,
        }

    def should_use_columnstore(self, table_name: str) -> bool:
        """Determine if table should use COLUMNSTORE based on naming patterns."""
        for pattern in self.COLUMNSTORE_PATTERNS:
            if re.search(pattern, table_name, re.IGNORECASE):
                return True
        return False

    def should_use_rowstore(self, table_name: str) -> bool:
        """Determine if table should use ROWSTORE based on naming patterns."""
        for pattern in self.ROWSTORE_PATTERNS:
            if re.search(pattern, table_name, re.IGNORECASE):
                return True
        return False

    def extract_table_name(self, sql: str) -> str:
        """Extract table name from CREATE TABLE statement."""
        match = re.search(r'CREATE\s+TABLE\s+`([^`]+)`', sql, re.IGNORECASE)
        if match:
            return match.group(1)
        return ""

    def remove_mysql_comments(self, sql: str) -> str:
        """Remove MySQL-specific version comments."""
        # Remove /*!xxxxx ... */ style comments
        sql = re.sub(r'/\*!\d+\s+([^*]*)\*/', r'\1', sql)
        return sql

    def convert_charset_declarations(self, sql: str) -> str:
        """Convert character set declarations to SingleStore-compatible format."""
        # Convert utf8mb3 to utf8
        sql = sql.replace('utf8mb3', 'utf8')

        # Remove ENCRYPTION directives
        sql = re.sub(r"DEFAULT ENCRYPTION='[NY]'", '', sql)

        return sql

    def convert_engine_declaration(self, sql: str, table_name: str) -> str:
        """Convert InnoDB ENGINE to appropriate SingleStore storage engine."""
        # Determine storage engine
        if self.should_use_columnstore(table_name):
            storage = "COLUMNSTORE"
            self.conversion_stats['columnstore_tables'] += 1
        elif self.should_use_rowstore(table_name):
            storage = "ROWSTORE"
            self.conversion_stats['rowstore_tables'] += 1
        else:
            # Default to ROWSTORE for unknown patterns (safer for compatibility)
            storage = "ROWSTORE"
            self.conversion_stats['rowstore_tables'] += 1

        # Replace ENGINE=InnoDB with appropriate storage
        sql = re.sub(
            r'ENGINE=InnoDB',
            f'/* ENGINE=InnoDB */ -- Converted to {storage}',
            sql,
            flags=re.IGNORECASE
        )

        return sql, storage

    def extract_partition_key(self, sql: str) -> Tuple[str, str]:
        """Extract partition key from PARTITION BY clause."""
        # Look for PARTITION BY RANGE(column) or PARTITION BY RANGE(YEAR(column))
        match = re.search(
            r'PARTITION\s+BY\s+RANGE\s*\((?:YEAR\()?`?([^)`]+)`?\)?',
            sql,
            re.IGNORECASE
        )
        if match:
            return match.group(1), 'date'
        return '', ''

    def remove_partitioning(self, sql: str) -> str:
        """Remove MySQL partitioning syntax."""
        # Find and remove PARTITION BY RANGE blocks using manual parsing
        # This is more reliable than regex for nested parentheses

        pattern = re.compile(r'\bPARTITION\s+BY\s+RANGE', re.IGNORECASE)
        match = pattern.search(sql)

        if not match:
            return sql

        # Found partition start, now find the end by balancing parentheses
        # The structure is: PARTITION BY RANGE (expr) (partition_list)
        # We need to skip the first paren group (the expr) and remove everything including the second group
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
                        # This closes the RANGE expression, continue to find partition list
                        first_group_closed = True
                    else:
                        # This closes the partition list, we're done
                        end_pos = pos + 1
                        while end_pos < len(sql) and sql[end_pos] in ' \t\n\r':
                            end_pos += 1
                        if end_pos < len(sql) and sql[end_pos] == ';':
                            end_pos += 1

                        # Remove the partition block
                        sql = sql[:start_pos] + ';' + sql[end_pos:]
                        self.conversion_stats['partitions_converted'] += 1
                        break
            pos += 1

        return sql

    def add_shard_key_with_hint(self, sql: str, table_name: str, partition_key_hint: str = None) -> str:
        """Add appropriate SHARD KEY for distributed performance."""
        # Determine best shard key based on table structure
        shard_key = None

        # Prefer partition key if provided
        if partition_key_hint:
            shard_key = partition_key_hint
        # Check for common foreign key patterns
        elif 'dossier_id' in sql:
            shard_key = 'dossier_id'
        elif 'company_id' in sql:
            shard_key = 'company_id'
        elif 'customer_id' in sql:
            shard_key = 'customer_id'
        elif 'id' in sql and 'PRIMARY KEY (`id`)' in sql:
            shard_key = 'id'

        if shard_key:
            # Add SHARD KEY before the closing parenthesis of CREATE TABLE
            # Find the last closing paren before ENGINE declaration
            pattern = r'(\)\s*)(ENGINE=|/\*\s*ENGINE=)'
            replacement = f',\n  SHARD KEY (`{shard_key}`) /* Added for distributed performance */\n\\1\\2'
            sql = re.sub(pattern, replacement, sql, count=1)

        return sql

    def mark_foreign_keys_as_reference(self, sql: str) -> str:
        """Add comments to foreign key constraints noting they're reference-only."""
        # Count foreign keys
        fk_count = len(re.findall(r'CONSTRAINT\s+`[^`]+`\s+FOREIGN\s+KEY', sql, re.IGNORECASE))
        self.conversion_stats['foreign_keys_marked'] += fk_count

        # Add comment before each CONSTRAINT
        sql = re.sub(
            r'(CONSTRAINT\s+`[^`]+`\s+FOREIGN\s+KEY)',
            r'/* Reference only - not enforced */ \1',
            sql,
            flags=re.IGNORECASE
        )

        return sql

    def add_storage_directive(self, sql: str, storage: str) -> str:
        """Add explicit storage directive at end of CREATE TABLE."""
        # Add storage directive before charset/collate if present, otherwise at end
        if 'DEFAULT CHARSET' in sql:
            sql = re.sub(
                r'(DEFAULT CHARSET)',
                f'{storage} \\1',
                sql,
                count=1
            )
        else:
            # Add at the very end before semicolon
            sql = re.sub(r';$', f' {storage};', sql.rstrip())

        return sql

    def adjust_auto_increment(self, sql: str) -> str:
        """Adjust AUTO_INCREMENT for SingleStore distributed behavior."""
        # SingleStore handles AUTO_INCREMENT differently in distributed mode
        # Add comment to explain this
        if 'AUTO_INCREMENT' in sql:
            sql = re.sub(
                r'AUTO_INCREMENT=(\d+)',
                r'/* AUTO_INCREMENT=\1 - SingleStore handles this in distributed mode */',
                sql
            )

        return sql

    def convert_database_creation(self, sql: str) -> str:
        """Convert CREATE DATABASE statement to SingleStore format."""
        if 'CREATE DATABASE' in sql.upper():
            # Remove MySQL-specific options
            sql = re.sub(r'/\*!40100.*?\*/', '', sql)
            sql = re.sub(r'/\*!80016.*?\*/', '', sql)

            # Ensure proper character set
            if 'DEFAULT CHARACTER SET' not in sql.upper():
                sql = sql.rstrip().rstrip(';')
                sql += ' DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;'

        return sql

    def add_migration_header(self, original_filename: str) -> str:
        """Add header comment to migrated file."""
        return f"""-- SingleStore DDL Migration (Compatibility Version)
-- Source: {original_filename}
-- Migrated from MySQL to SingleStore
--
-- Notes:
--   - Foreign keys are reference-only (not enforced)
--   - Storage engine chosen based on table usage pattern
--   - Shard keys added for distributed performance
--   - Original partitioning converted to shard keys

"""

    def convert_ddl(self, sql: str, table_name: str = None) -> str:
        """Main conversion method that applies all transformations."""
        # Extract table name if not provided
        if not table_name:
            table_name = self.extract_table_name(sql)

        # Apply conversions in order
        sql = self.remove_mysql_comments(sql)
        sql = self.convert_charset_declarations(sql)
        sql = self.mark_foreign_keys_as_reference(sql)

        # Extract partition key BEFORE removing partitions (we need this for shard key)
        partition_key, _ = self.extract_partition_key(sql)

        # Handle partitioning - remove after extraction
        if 'PARTITION BY' in sql.upper():
            sql = self.remove_partitioning(sql)

        # Handle ENGINE conversion
        sql, storage = self.convert_engine_declaration(sql, table_name)

        # Add shard key for distributed performance
        if 'CREATE TABLE' in sql.upper():
            # Pass the extracted partition key
            sql = self.add_shard_key_with_hint(sql, table_name, partition_key)
            sql = self.add_storage_directive(sql, storage)

        # Handle DATABASE creation
        if 'CREATE DATABASE' in sql.upper():
            sql = self.convert_database_creation(sql)

        # Adjust AUTO_INCREMENT
        sql = self.adjust_auto_increment(sql)

        return sql

    def convert_file(self, input_path: Path, output_path: Path) -> bool:
        """Convert a single MySQL DDL file to SingleStore format."""
        try:
            # Read input file
            with open(input_path, 'r', encoding='utf-8') as f:
                sql = f.read()

            # Extract table name
            table_name = self.extract_table_name(sql)

            # Convert DDL
            converted_sql = self.convert_ddl(sql, table_name)

            # Add migration header
            header = self.add_migration_header(input_path.name)
            converted_sql = header + converted_sql

            # Write output file
            output_path.parent.mkdir(parents=True, exist_ok=True)
            with open(output_path, 'w', encoding='utf-8') as f:
                f.write(converted_sql)

            self.conversion_stats['converted_files'] += 1
            return True

        except Exception as e:
            print(f"Error converting {input_path}: {e}")
            self.conversion_stats['errors'] += 1
            return False

    def convert_directory(self, input_dir: Path, output_dir: Path):
        """Convert all DDL files in a directory."""
        input_files = sorted(input_dir.glob('*.sql'))
        self.conversion_stats['total_files'] = len(input_files)

        print(f"Converting {len(input_files)} MySQL DDL files to SingleStore format...")
        print(f"Input:  {input_dir}")
        print(f"Output: {output_dir}")
        print("-" * 80)

        for i, input_file in enumerate(input_files, 1):
            output_file = output_dir / input_file.name

            if self.convert_file(input_file, output_file):
                print(f"[{i:3}/{len(input_files)}] {input_file.name} -> {output_file.name}")
            else:
                print(f"[{i:3}/{len(input_files)}] FAILED: {input_file.name}")

        print("-" * 80)
        self.print_summary()

    def print_summary(self):
        """Print conversion statistics."""
        stats = self.conversion_stats
        print("\nConversion Summary:")
        print(f"  Total files:              {stats['total_files']}")
        print(f"  Successfully converted:   {stats['converted_files']}")
        print(f"  Errors:                   {stats['errors']}")
        print(f"  Partitions converted:     {stats['partitions_converted']}")
        print(f"  Foreign keys marked:      {stats['foreign_keys_marked']}")
        print(f"  COLUMNSTORE tables:       {stats['columnstore_tables']}")
        print(f"  ROWSTORE tables:          {stats['rowstore_tables']}")
        print()

        if stats['errors'] == 0:
            print("Migration completed successfully!")
        else:
            print(f"Migration completed with {stats['errors']} errors.")


def main():
    """Main entry point."""
    # Set up paths
    base_dir = Path(__file__).parent
    input_dir = base_dir / 'mysql_bright_analytics' / 'DDL'
    output_dir = base_dir / 'singlestore_bright_analytics' / 'DDL' / 'compatibility'

    # Validate input directory
    if not input_dir.exists():
        print(f"Error: Input directory not found: {input_dir}")
        sys.exit(1)

    # Create output directory
    output_dir.mkdir(parents=True, exist_ok=True)

    # Run conversion
    converter = MySQLToSingleStoreConverter()
    converter.convert_directory(input_dir, output_dir)


if __name__ == '__main__':
    main()
