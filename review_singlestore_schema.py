#!/usr/bin/env python3
"""
SingleStore Schema Best Practices Validator

Reviews all converted tables against SingleStore 2025 best practices:
- Shard key selection and optimization
- Sort key requirements for columnstore tables
- Primary key design
- Storage engine appropriateness
- Multi-tenant isolation patterns
- Index recommendations

Based on official SingleStore documentation (2024-2025):
- Understanding Shard Key Selection
- Understanding Sort Key Selection
- Optimizing Table Data Structures
- Designing for Multi-Tenant Applications
"""

import re
import sys
from pathlib import Path
from typing import Dict, List, Tuple, Optional
from dataclasses import dataclass, field
from enum import Enum


class StorageEngine(Enum):
    ROWSTORE = "ROWSTORE"
    COLUMNSTORE = "COLUMNSTORE"
    UNKNOWN = "UNKNOWN"


class Severity(Enum):
    CRITICAL = "🔴 CRITICAL"
    WARNING = "🟡 WARNING"
    INFO = "🔵 INFO"
    SUCCESS = "🟢 SUCCESS"


@dataclass
class Column:
    name: str
    data_type: str
    nullable: bool = True
    default: Optional[str] = None


@dataclass
class Index:
    name: str
    columns: List[str]
    is_unique: bool = False
    is_primary: bool = False


@dataclass
class ForeignKey:
    name: str
    columns: List[str]
    ref_table: str
    ref_columns: List[str]


@dataclass
class TableSchema:
    name: str
    storage_engine: StorageEngine
    columns: List[Column] = field(default_factory=list)
    primary_key: Optional[Index] = None
    shard_key: Optional[List[str]] = None
    sort_key: Optional[List[str]] = None
    indexes: List[Index] = field(default_factory=list)
    foreign_keys: List[ForeignKey] = field(default_factory=list)
    unique_keys: List[Index] = field(default_factory=list)


@dataclass
class Issue:
    severity: Severity
    category: str
    message: str
    recommendation: str


class SchemaParser:
    """Parse SingleStore DDL to extract table structure."""

    def parse_file(self, file_path: Path) -> Optional[TableSchema]:
        """Parse a single SQL file and extract table schema."""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                sql = f.read()

            # Extract table name
            table_match = re.search(r'CREATE TABLE `([^`]+)`', sql, re.IGNORECASE)
            if not table_match:
                return None

            table_name = table_match.group(1)

            # Extract storage engine
            storage_engine = StorageEngine.UNKNOWN
            if 'COLUMNSTORE' in sql:
                storage_engine = StorageEngine.COLUMNSTORE
            elif 'ROWSTORE' in sql:
                storage_engine = StorageEngine.ROWSTORE

            schema = TableSchema(name=table_name, storage_engine=storage_engine)

            # Extract columns
            schema.columns = self._parse_columns(sql)

            # Extract primary key
            schema.primary_key = self._parse_primary_key(sql)

            # Extract shard key
            schema.shard_key = self._parse_shard_key(sql)

            # Extract sort key (columnstore)
            schema.sort_key = self._parse_sort_key(sql)

            # Extract indexes
            schema.indexes = self._parse_indexes(sql)

            # Extract unique keys
            schema.unique_keys = self._parse_unique_keys(sql)

            # Extract foreign keys
            schema.foreign_keys = self._parse_foreign_keys(sql)

            return schema

        except Exception as e:
            print(f"Error parsing {file_path}: {e}")
            return None

    def _parse_columns(self, sql: str) -> List[Column]:
        """Extract column definitions."""
        columns = []
        # Match column definitions (simplified)
        pattern = r'`([^`]+)`\s+([\w()]+(?:\s+unsigned)?)'
        matches = re.finditer(pattern, sql)

        for match in matches:
            col_name = match.group(1)
            col_type = match.group(2)
            # Skip if it's a constraint name or key name
            if col_name in ['PRIMARY', 'KEY', 'CONSTRAINT', 'FOREIGN', 'UNIQUE', 'INDEX']:
                continue
            columns.append(Column(name=col_name, data_type=col_type))

        return columns

    def _parse_primary_key(self, sql: str) -> Optional[Index]:
        """Extract primary key definition."""
        match = re.search(r'PRIMARY KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if match:
            cols = [c.strip().strip('`') for c in match.group(1).split(',')]
            return Index(name='PRIMARY', columns=cols, is_primary=True, is_unique=True)
        return None

    def _parse_shard_key(self, sql: str) -> Optional[List[str]]:
        """Extract shard key definition."""
        match = re.search(r'SHARD KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if match:
            return [c.strip().strip('`') for c in match.group(1).split(',')]
        return None

    def _parse_sort_key(self, sql: str) -> Optional[List[str]]:
        """Extract sort key definition."""
        match = re.search(r'(?:SORT|KEY)\s+KEY\s*\(([^)]+)\)', sql, re.IGNORECASE)
        if match:
            return [c.strip().strip('`') for c in match.group(1).split(',')]
        return None

    def _parse_indexes(self, sql: str) -> List[Index]:
        """Extract regular index definitions."""
        indexes = []
        pattern = r'KEY\s+`([^`]+)`\s*\(([^)]+)\)'
        matches = re.finditer(pattern, sql, re.IGNORECASE)

        for match in matches:
            idx_name = match.group(1)
            cols = [c.strip().strip('`') for c in match.group(2).split(',')]
            indexes.append(Index(name=idx_name, columns=cols))

        return indexes

    def _parse_unique_keys(self, sql: str) -> List[Index]:
        """Extract unique key definitions."""
        unique_keys = []
        pattern = r'UNIQUE KEY\s+`([^`]+)`\s*\(([^)]+)\)'
        matches = re.finditer(pattern, sql, re.IGNORECASE)

        for match in matches:
            idx_name = match.group(1)
            cols = [c.strip().strip('`') for c in match.group(2).split(',')]
            unique_keys.append(Index(name=idx_name, columns=cols, is_unique=True))

        return unique_keys

    def _parse_foreign_keys(self, sql: str) -> List[ForeignKey]:
        """Extract foreign key definitions."""
        fks = []
        pattern = r'CONSTRAINT\s+`([^`]+)`\s+FOREIGN KEY\s*\(([^)]+)\)\s+REFERENCES\s+`([^`]+)`\s*\(([^)]+)\)'
        matches = re.finditer(pattern, sql, re.IGNORECASE)

        for match in matches:
            fk_name = match.group(1)
            cols = [c.strip().strip('`') for c in match.group(2).split(',')]
            ref_table = match.group(3)
            ref_cols = [c.strip().strip('`') for c in match.group(4).split(',')]
            fks.append(ForeignKey(name=fk_name, columns=cols, ref_table=ref_table, ref_columns=ref_cols))

        return fks


class BestPracticesValidator:
    """Validate table schemas against SingleStore best practices."""

    # Multi-tenant shard key candidates
    TENANT_KEYS = ['dossier_id', 'company_id', 'tenant_id', 'customer_id']

    # Time-series columns for sort keys
    TIME_COLUMNS = ['date', 'created_at', 'updated_at', 'timestamp', 'datetime']

    # High cardinality columns (good for shard keys)
    HIGH_CARDINALITY_PATTERNS = [r'.*_id$', r'id$', r'hash$', r'uuid$', r'guid$']

    def validate(self, schema: TableSchema) -> List[Issue]:
        """Run all validation checks on a table schema."""
        issues = []

        # 1. Check shard key requirements
        issues.extend(self._validate_shard_key(schema))

        # 2. Check sort key for columnstore
        issues.extend(self._validate_sort_key(schema))

        # 3. Check primary key design
        issues.extend(self._validate_primary_key(schema))

        # 4. Check storage engine appropriateness
        issues.extend(self._validate_storage_engine(schema))

        # 5. Check multi-tenant isolation
        issues.extend(self._validate_multi_tenant(schema))

        # 6. Check index design
        issues.extend(self._validate_indexes(schema))

        return issues

    def _validate_shard_key(self, schema: TableSchema) -> List[Issue]:
        """Validate shard key selection and design."""
        issues = []

        if not schema.shard_key:
            issues.append(Issue(
                severity=Severity.CRITICAL,
                category="Shard Key",
                message="No shard key defined",
                recommendation="Add SHARD KEY clause. Without explicit shard key, PRIMARY KEY will be used, which may not be optimal for distributed queries."
            ))
            return issues

        # Check shard key is subset of primary key
        if schema.primary_key:
            pk_cols = set(schema.primary_key.columns)
            shard_cols = set(schema.shard_key)
            if not shard_cols.issubset(pk_cols):
                issues.append(Issue(
                    severity=Severity.CRITICAL,
                    category="Shard Key",
                    message=f"Shard key {schema.shard_key} is not a subset of primary key {schema.primary_key.columns}",
                    recommendation="SingleStore requires shard key columns to be a subset of primary key columns. Update primary key to include shard key columns."
                ))

        # Check for multi-column shard key
        if len(schema.shard_key) > 1:
            issues.append(Issue(
                severity=Severity.WARNING,
                category="Shard Key",
                message=f"Multi-column shard key: {schema.shard_key}",
                recommendation="Multi-column shard keys require exact match on ALL columns for partition pruning. Consider using single column if possible."
            ))

        # Check if shard key has good cardinality
        shard_col = schema.shard_key[0]
        if shard_col in ['type', 'status', 'category', 'flag', 'is_active', 'is_deleted']:
            issues.append(Issue(
                severity=Severity.WARNING,
                category="Shard Key",
                message=f"Low cardinality shard key: {shard_col}",
                recommendation="Low cardinality shard keys cause uneven data distribution. Consider using tenant_id, user_id, or id column instead."
            ))

        # Check for tenant isolation
        has_tenant_key = any(tk in schema.shard_key for tk in self.TENANT_KEYS)
        has_tenant_col = any(tk in [c.name for c in schema.columns] for tk in self.TENANT_KEYS)

        if has_tenant_col and not has_tenant_key:
            tenant_col = next(tk for tk in self.TENANT_KEYS if tk in [c.name for c in schema.columns])
            issues.append(Issue(
                severity=Severity.INFO,
                category="Shard Key",
                message=f"Table has {tenant_col} but not used as shard key",
                recommendation=f"For multi-tenant isolation, consider: SHARD KEY (`{tenant_col}`). This ensures tenant data stays together and enables partition pruning."
            ))

        return issues

    def _validate_sort_key(self, schema: TableSchema) -> List[Issue]:
        """Validate sort key for columnstore tables."""
        issues = []

        if schema.storage_engine != StorageEngine.COLUMNSTORE:
            return issues

        if not schema.sort_key:
            issues.append(Issue(
                severity=Severity.CRITICAL,
                category="Sort Key",
                message="COLUMNSTORE table missing sort key",
                recommendation="Add SORT KEY clause for segment elimination. Choose column(s) commonly used in WHERE, GROUP BY, ORDER BY clauses. Example: SORT KEY (date) or SORT KEY (dossier_id, date)"
            ))
            return issues

        # Check if sort key matches common query patterns
        sort_col = schema.sort_key[0]

        # Check for time-series data
        has_time_col = any(tc in [c.name for c in schema.columns] for tc in self.TIME_COLUMNS)
        time_in_sort = any(tc in schema.sort_key for tc in self.TIME_COLUMNS)

        if has_time_col and not time_in_sort:
            time_col = next(tc for tc in self.TIME_COLUMNS if tc in [c.name for c in schema.columns])
            issues.append(Issue(
                severity=Severity.INFO,
                category="Sort Key",
                message=f"Time column {time_col} not in sort key",
                recommendation=f"For time-series queries, add {time_col} to sort key: SORT KEY ({time_col}) or SORT KEY (tenant_id, {time_col})"
            ))

        # Check if shard key and sort key match (better compression)
        if schema.shard_key and schema.shard_key[0] != schema.sort_key[0]:
            issues.append(Issue(
                severity=Severity.INFO,
                category="Sort Key",
                message=f"Sort key {schema.sort_key[0]} differs from shard key {schema.shard_key[0]}",
                recommendation="Setting shard key and sort key on the same column improves data compression and query performance."
            ))

        return issues

    def _validate_primary_key(self, schema: TableSchema) -> List[Issue]:
        """Validate primary key design."""
        issues = []

        if not schema.primary_key:
            issues.append(Issue(
                severity=Severity.WARNING,
                category="Primary Key",
                message="No primary key defined",
                recommendation="Add PRIMARY KEY for data integrity and query optimization. SingleStore uses primary key as shard key if no shard key specified."
            ))
            return issues

        # Check for composite primary key with many columns
        if len(schema.primary_key.columns) > 3:
            issues.append(Issue(
                severity=Severity.WARNING,
                category="Primary Key",
                message=f"Wide primary key with {len(schema.primary_key.columns)} columns",
                recommendation="Wide primary keys increase index overhead. Consider using surrogate key (id) if appropriate."
            ))

        # Check if AUTO_INCREMENT column is in composite key
        pk_cols = schema.primary_key.columns
        if len(pk_cols) > 1 and 'id' in pk_cols:
            issues.append(Issue(
                severity=Severity.INFO,
                category="Primary Key",
                message="Composite primary key includes id column",
                recommendation="Verify this is intentional. For partitioned queries, ensure shard key column is included in WHERE clauses."
            ))

        return issues

    def _validate_storage_engine(self, schema: TableSchema) -> List[Issue]:
        """Validate storage engine choice."""
        issues = []

        if schema.storage_engine == StorageEngine.UNKNOWN:
            issues.append(Issue(
                severity=Severity.WARNING,
                category="Storage Engine",
                message="Storage engine not explicitly specified",
                recommendation="Specify ROWSTORE or COLUMNSTORE based on workload. ROWSTORE for transactional, COLUMNSTORE for analytical."
            ))
            return issues

        # Check if columnstore is appropriate
        if schema.storage_engine == StorageEngine.COLUMNSTORE:
            # Check for frequent update patterns (bad for columnstore)
            if 'updated_at' in [c.name for c in schema.columns]:
                if not any(pattern in schema.name for pattern in ['_c\\d+', '_lines', 'history', 'log']):
                    issues.append(Issue(
                        severity=Severity.INFO,
                        category="Storage Engine",
                        message="COLUMNSTORE with updated_at column",
                        recommendation="COLUMNSTORE is optimized for append-only workloads. Frequent updates degrade performance. Consider ROWSTORE if updates are common."
                    ))

        # Check if table naming suggests wrong storage type
        if '_tc' in schema.name or 'transaction' in schema.name.lower():
            if schema.storage_engine == StorageEngine.COLUMNSTORE and not ('_c' in schema.name or '_lines' in schema.name):
                issues.append(Issue(
                    severity=Severity.INFO,
                    category="Storage Engine",
                    message="Transaction table using COLUMNSTORE",
                    recommendation="Transaction tables typically benefit from ROWSTORE unless they are pre-aggregated (suffix _c*) or historical data."
                ))

        return issues

    def _validate_multi_tenant(self, schema: TableSchema) -> List[Issue]:
        """Validate multi-tenant isolation patterns."""
        issues = []

        # Check if table has tenant identifier
        tenant_cols = [c.name for c in schema.columns if c.name in self.TENANT_KEYS]

        if not tenant_cols:
            # No tenant column - could be shared reference data
            if schema.name not in ['users', 'countries', 'currencies', 'data_types', 'periodicities', 'modules']:
                issues.append(Issue(
                    severity=Severity.INFO,
                    category="Multi-Tenant",
                    message="No tenant identifier found",
                    recommendation="If this is tenant-specific data, add tenant_id/dossier_id column for data isolation."
                ))
            return issues

        tenant_col = tenant_cols[0]

        # Check if tenant column is in shard key (best practice for isolation)
        if schema.shard_key and tenant_col in schema.shard_key:
            issues.append(Issue(
                severity=Severity.SUCCESS,
                category="Multi-Tenant",
                message=f"Tenant isolation via shard key: {tenant_col}",
                recommendation="Good! Tenant data is isolated across partitions for better performance and security."
            ))
        else:
            issues.append(Issue(
                severity=Severity.WARNING,
                category="Multi-Tenant",
                message=f"Tenant column {tenant_col} not in shard key",
                recommendation=f"Add {tenant_col} to shard key for tenant isolation: SHARD KEY (`{tenant_col}`) or SHARD KEY (`{tenant_col}`, `id`)"
            ))

        # Check if tenant column is indexed
        tenant_indexed = any(tenant_col in idx.columns for idx in schema.indexes)
        if not tenant_indexed and schema.shard_key and tenant_col not in schema.shard_key:
            issues.append(Issue(
                severity=Severity.WARNING,
                category="Multi-Tenant",
                message=f"Tenant column {tenant_col} not indexed",
                recommendation=f"Add index on {tenant_col} for efficient tenant filtering: KEY `idx_{tenant_col}` (`{tenant_col}`)"
            ))

        return issues

    def _validate_indexes(self, schema: TableSchema) -> List[Issue]:
        """Validate index design."""
        issues = []

        # Check for redundant indexes
        for i, idx1 in enumerate(schema.indexes):
            for idx2 in schema.indexes[i + 1:]:
                if idx1.columns[0] == idx2.columns[0]:
                    issues.append(Issue(
                        severity=Severity.INFO,
                        category="Indexes",
                        message=f"Potentially redundant indexes: {idx1.name} and {idx2.name}",
                        recommendation="Review if both indexes are needed. Leading column match means one may be redundant."
                    ))

        # Check for too many indexes (overhead)
        if len(schema.indexes) > 10:
            issues.append(Issue(
                severity=Severity.WARNING,
                category="Indexes",
                message=f"Table has {len(schema.indexes)} indexes",
                recommendation="Too many indexes increase write overhead. Review and remove unused indexes."
            ))

        # Check for foreign key indexes (important for joins)
        for fk in schema.foreign_keys:
            fk_col = fk.columns[0]
            is_indexed = any(fk_col in idx.columns for idx in schema.indexes)
            is_in_pk = schema.primary_key and fk_col in schema.primary_key.columns

            if not is_indexed and not is_in_pk:
                issues.append(Issue(
                    severity=Severity.WARNING,
                    category="Indexes",
                    message=f"Foreign key column {fk_col} not indexed",
                    recommendation=f"Add index on {fk_col} for efficient joins: KEY `idx_{fk_col}` (`{fk_col}`)"
                ))

        return issues


class ReportGenerator:
    """Generate detailed validation reports."""

    def __init__(self):
        self.stats = {
            'total_tables': 0,
            'critical_issues': 0,
            'warnings': 0,
            'info': 0,
            'success': 0,
            'columnstore_tables': 0,
            'rowstore_tables': 0,
            'tables_with_issues': 0,
            'tables_perfect': 0,
        }

    def generate_summary(self, results: Dict[str, List[Issue]]):
        """Generate summary report."""
        print("\n" + "=" * 100)
        print("SINGLESTORE SCHEMA VALIDATION REPORT")
        print("=" * 100)
        print("\n📊 SUMMARY STATISTICS\n")

        for table_name, issues in results.items():
            self.stats['total_tables'] += 1

            if not issues:
                self.stats['tables_perfect'] += 1
            else:
                self.stats['tables_with_issues'] += 1

            for issue in issues:
                if issue.severity == Severity.CRITICAL:
                    self.stats['critical_issues'] += 1
                elif issue.severity == Severity.WARNING:
                    self.stats['warnings'] += 1
                elif issue.severity == Severity.INFO:
                    self.stats['info'] += 1
                elif issue.severity == Severity.SUCCESS:
                    self.stats['success'] += 1

        print(f"  Total Tables Reviewed:        {self.stats['total_tables']}")
        print(f"  Tables with Issues:           {self.stats['tables_with_issues']}")
        print(f"  Tables Perfect:               {self.stats['tables_perfect']}")
        print(f"\n  🔴 Critical Issues:           {self.stats['critical_issues']}")
        print(f"  🟡 Warnings:                  {self.stats['warnings']}")
        print(f"  🔵 Informational:             {self.stats['info']}")
        print(f"  🟢 Best Practices Applied:    {self.stats['success']}")

    def generate_detailed_report(self, results: Dict[str, List[Issue]], output_file: Path):
        """Generate detailed markdown report."""
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write("# SingleStore Schema Validation Report\n\n")
            f.write("**Generated:** 2025-10-10\n\n")
            f.write("**Based on:** SingleStore Best Practices (2024-2025)\n\n")

            f.write("## Executive Summary\n\n")
            f.write(f"- **Total Tables:** {self.stats['total_tables']}\n")
            f.write(f"- **Critical Issues:** {self.stats['critical_issues']}\n")
            f.write(f"- **Warnings:** {self.stats['warnings']}\n")
            f.write(f"- **Informational:** {self.stats['info']}\n")
            f.write(f"- **Best Practices Applied:** {self.stats['success']}\n\n")

            # Tables with critical issues
            critical_tables = [name for name, issues in results.items()
                             if any(i.severity == Severity.CRITICAL for i in issues)]

            if critical_tables:
                f.write("## 🔴 Critical Issues Requiring Immediate Attention\n\n")
                f.write(f"**{len(critical_tables)} tables** require immediate fixes:\n\n")

                for table_name in sorted(critical_tables):
                    issues = [i for i in results[table_name] if i.severity == Severity.CRITICAL]
                    f.write(f"### `{table_name}`\n\n")

                    for issue in issues:
                        f.write(f"**{issue.category}:** {issue.message}\n\n")
                        f.write(f"**Recommendation:** {issue.recommendation}\n\n")
                        f.write("---\n\n")

            # Detailed table-by-table report
            f.write("## Detailed Table Analysis\n\n")

            for table_name in sorted(results.keys()):
                issues = results[table_name]

                if not issues:
                    continue

                f.write(f"### `{table_name}`\n\n")

                # Group by severity
                for severity in [Severity.CRITICAL, Severity.WARNING, Severity.INFO, Severity.SUCCESS]:
                    severity_issues = [i for i in issues if i.severity == severity]
                    if not severity_issues:
                        continue

                    f.write(f"#### {severity.value}\n\n")

                    for issue in severity_issues:
                        f.write(f"**{issue.category}:** {issue.message}\n\n")
                        f.write(f"💡 *{issue.recommendation}*\n\n")

                f.write("---\n\n")


def main():
    """Main validation workflow."""
    # Set up paths
    base_dir = Path(__file__).parent
    schema_dir = base_dir / 'singlestore_bright_analytics' / 'DDL' / 'compatibility'
    output_file = schema_dir / 'VALIDATION_REPORT.md'

    if not schema_dir.exists():
        print(f"Error: Schema directory not found: {schema_dir}")
        sys.exit(1)

    print("🔍 SingleStore Schema Best Practices Validator")
    print("=" * 100)
    print(f"\nScanning directory: {schema_dir}")

    # Parse all schemas
    parser = SchemaParser()
    validator = BestPracticesValidator()
    schemas = {}

    sql_files = sorted(schema_dir.glob('*.sql'))
    print(f"Found {len(sql_files)} SQL files\n")

    for sql_file in sql_files:
        if sql_file.name == 'brana2_7bfdf39c-schema-create.sql':
            continue  # Skip database creation file

        schema = parser.parse_file(sql_file)
        if schema:
            schemas[schema.name] = schema

    print(f"Parsed {len(schemas)} table schemas\n")

    # Validate all schemas
    print("Validating against SingleStore best practices...")
    results = {}

    for table_name, schema in schemas.items():
        issues = validator.validate(schema)
        results[table_name] = issues

    # Generate reports
    report_gen = ReportGenerator()
    report_gen.generate_summary(results)
    report_gen.generate_detailed_report(results, output_file)

    print(f"\n📝 Detailed report saved to: {output_file}")

    # Return exit code based on critical issues
    if report_gen.stats['critical_issues'] > 0:
        print(f"\n⚠️  {report_gen.stats['critical_issues']} critical issues found!")
        sys.exit(1)
    else:
        print("\n✅ No critical issues found!")
        sys.exit(0)


if __name__ == '__main__':
    main()
