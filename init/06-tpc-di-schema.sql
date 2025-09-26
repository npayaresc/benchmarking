USE benchmark_db;

-- =============================================
-- TPC-DI SCHEMA (Data Integration Benchmark)
-- ETL/ELT operations, data warehouse loading
-- =============================================

-- Data Integration Status Tracking
CREATE TABLE IF NOT EXISTS di_messages (
    dm_id INT PRIMARY KEY AUTO_INCREMENT,
    dm_date_sk INT NOT NULL,
    dm_time_sk INT NOT NULL,
    dm_message_source VARCHAR(30) NOT NULL,
    dm_message_text VARCHAR(500) NOT NULL,
    dm_message_type ENUM('STATUS', 'WARNING', 'ERROR') NOT NULL,
    dm_message_data VARCHAR(200),
    INDEX idx_di_messages_date (dm_date_sk),
    INDEX idx_di_messages_type (dm_message_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Batch Control
CREATE TABLE IF NOT EXISTS batch_control (
    bc_id INT PRIMARY KEY AUTO_INCREMENT,
    bc_batch_number INT NOT NULL UNIQUE,
    bc_batch_date DATE NOT NULL,
    bc_status ENUM('RUNNING', 'COMPLETED', 'FAILED', 'CANCELLED') DEFAULT 'RUNNING',
    bc_start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    bc_end_time TIMESTAMP NULL,
    bc_records_processed INT DEFAULT 0,
    bc_records_rejected INT DEFAULT 0,
    bc_phase ENUM('EXTRACT', 'TRANSFORM', 'LOAD', 'VALIDATE') DEFAULT 'EXTRACT',
    INDEX idx_batch_control_number (bc_batch_number),
    INDEX idx_batch_control_date (bc_batch_date),
    INDEX idx_batch_control_status (bc_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Staging Tables for Raw Data Ingestion

-- Customer Staging
CREATE TABLE IF NOT EXISTS staging_customer (
    sc_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    sc_batch_id INT NOT NULL,
    sc_customer_id VARCHAR(20),
    sc_tax_id VARCHAR(20),
    sc_first_name VARCHAR(50),
    sc_last_name VARCHAR(50),
    sc_middle_initial CHAR(1),
    sc_gender CHAR(1),
    sc_tier TINYINT,
    sc_dob DATE,
    sc_address_line1 VARCHAR(100),
    sc_address_line2 VARCHAR(100),
    sc_postal_code VARCHAR(12),
    sc_city VARCHAR(50),
    sc_state_province VARCHAR(50),
    sc_country VARCHAR(50),
    sc_phone_1 VARCHAR(20),
    sc_phone_2 VARCHAR(20),
    sc_phone_3 VARCHAR(20),
    sc_email_1 VARCHAR(100),
    sc_email_2 VARCHAR(100),
    sc_national_tax_rate DECIMAL(6,5),
    sc_local_tax_rate DECIMAL(6,5),
    sc_agent_id VARCHAR(30),
    sc_credit_rating INT,
    sc_net_worth INT,
    sc_marketing_nameplate VARCHAR(100),
    sc_action_type CHAR(9), -- 'NEW', 'UPDATED', 'INACT'
    sc_action_ts TIMESTAMP,
    sc_record_status ENUM('PENDING', 'PROCESSED', 'REJECTED') DEFAULT 'PENDING',
    sc_error_message VARCHAR(500),
    sc_processed_at TIMESTAMP,
    FOREIGN KEY (sc_batch_id) REFERENCES batch_control(bc_id),
    INDEX idx_staging_customer_batch (sc_batch_id),
    INDEX idx_staging_customer_status (sc_record_status),
    INDEX idx_staging_customer_action (sc_action_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Account Staging
CREATE TABLE IF NOT EXISTS staging_account (
    sa_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    sa_batch_id INT NOT NULL,
    sa_account_id VARCHAR(20),
    sa_customer_id VARCHAR(20),
    sa_account_desc VARCHAR(100),
    sa_tax_status TINYINT,
    sa_broker_id VARCHAR(20),
    sa_action_type CHAR(9),
    sa_action_ts TIMESTAMP,
    sa_record_status ENUM('PENDING', 'PROCESSED', 'REJECTED') DEFAULT 'PENDING',
    sa_error_message VARCHAR(500),
    sa_processed_at TIMESTAMP,
    FOREIGN KEY (sa_batch_id) REFERENCES batch_control(bc_id),
    INDEX idx_staging_account_batch (sa_batch_id),
    INDEX idx_staging_account_customer (sa_customer_id),
    INDEX idx_staging_account_status (sa_record_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Trade Staging
CREATE TABLE IF NOT EXISTS staging_trade (
    st_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    st_batch_id INT NOT NULL,
    st_trade_id VARCHAR(20),
    st_trade_dts TIMESTAMP,
    st_status_id VARCHAR(10),
    st_type_id VARCHAR(10),
    st_cash_flag BOOLEAN,
    st_symbol VARCHAR(15),
    st_quantity INT,
    st_bid_price DECIMAL(8,2),
    st_account_id VARCHAR(20),
    st_executed_by VARCHAR(100),
    st_trade_price DECIMAL(8,2),
    st_charged_fee DECIMAL(10,2),
    st_commission DECIMAL(10,2),
    st_tax DECIMAL(10,2),
    st_settlement_cash_type VARCHAR(40),
    st_settlement_cash_due_date DATE,
    st_settlement_amount DECIMAL(10,2),
    st_record_status ENUM('PENDING', 'PROCESSED', 'REJECTED') DEFAULT 'PENDING',
    st_error_message VARCHAR(500),
    st_processed_at TIMESTAMP,
    FOREIGN KEY (st_batch_id) REFERENCES batch_control(bc_id),
    INDEX idx_staging_trade_batch (st_batch_id),
    INDEX idx_staging_trade_account (st_account_id),
    INDEX idx_staging_trade_symbol (st_symbol),
    INDEX idx_staging_trade_status (st_record_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Cash Transaction Staging
CREATE TABLE IF NOT EXISTS staging_cash_transaction (
    sct_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    sct_batch_id INT NOT NULL,
    sct_trade_id VARCHAR(20),
    sct_cash_transaction_dts TIMESTAMP,
    sct_cash_transaction_amount DECIMAL(10,2),
    sct_cash_transaction_name VARCHAR(100),
    sct_record_status ENUM('PENDING', 'PROCESSED', 'REJECTED') DEFAULT 'PENDING',
    sct_error_message VARCHAR(500),
    sct_processed_at TIMESTAMP,
    FOREIGN KEY (sct_batch_id) REFERENCES batch_control(bc_id),
    INDEX idx_staging_cash_batch (sct_batch_id),
    INDEX idx_staging_cash_trade (sct_trade_id),
    INDEX idx_staging_cash_status (sct_record_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Holding Staging
CREATE TABLE IF NOT EXISTS staging_holding (
    sh_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    sh_batch_id INT NOT NULL,
    sh_trade_id VARCHAR(20),
    sh_account_id VARCHAR(20),
    sh_symbol VARCHAR(15),
    sh_trade_dts TIMESTAMP,
    sh_price DECIMAL(8,2),
    sh_quantity INT,
    sh_record_status ENUM('PENDING', 'PROCESSED', 'REJECTED') DEFAULT 'PENDING',
    sh_error_message VARCHAR(500),
    sh_processed_at TIMESTAMP,
    FOREIGN KEY (sh_batch_id) REFERENCES batch_control(bc_id),
    INDEX idx_staging_holding_batch (sh_batch_id),
    INDEX idx_staging_holding_account (sh_account_id),
    INDEX idx_staging_holding_symbol (sh_symbol),
    INDEX idx_staging_holding_status (sh_record_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Data Quality Control Tables

-- Data Quality Rules
CREATE TABLE IF NOT EXISTS data_quality_rules (
    dqr_id INT PRIMARY KEY AUTO_INCREMENT,
    dqr_name VARCHAR(100) NOT NULL,
    dqr_table_name VARCHAR(50) NOT NULL,
    dqr_column_name VARCHAR(50),
    dqr_rule_type ENUM('NOT_NULL', 'RANGE', 'FORMAT', 'REFERENCE', 'CUSTOM') NOT NULL,
    dqr_rule_definition TEXT NOT NULL,
    dqr_severity ENUM('WARNING', 'ERROR', 'CRITICAL') DEFAULT 'ERROR',
    dqr_active BOOLEAN DEFAULT TRUE,
    dqr_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dqr_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_dqr_table (dqr_table_name),
    INDEX idx_dqr_active (dqr_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Data Quality Results
CREATE TABLE IF NOT EXISTS data_quality_results (
    dqres_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    dqres_batch_id INT NOT NULL,
    dqres_rule_id INT NOT NULL,
    dqres_table_name VARCHAR(50) NOT NULL,
    dqres_record_id BIGINT,
    dqres_column_name VARCHAR(50),
    dqres_failed_value VARCHAR(500),
    dqres_error_message VARCHAR(500),
    dqres_severity ENUM('WARNING', 'ERROR', 'CRITICAL') NOT NULL,
    dqres_found_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dqres_resolved BOOLEAN DEFAULT FALSE,
    dqres_resolved_at TIMESTAMP,
    FOREIGN KEY (dqres_batch_id) REFERENCES batch_control(bc_id),
    FOREIGN KEY (dqres_rule_id) REFERENCES data_quality_rules(dqr_id),
    INDEX idx_dqres_batch (dqres_batch_id),
    INDEX idx_dqres_rule (dqres_rule_id),
    INDEX idx_dqres_severity (dqres_severity),
    INDEX idx_dqres_resolved (dqres_resolved)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ETL Process Monitoring

-- ETL Jobs Configuration
CREATE TABLE IF NOT EXISTS etl_jobs (
    ej_id INT PRIMARY KEY AUTO_INCREMENT,
    ej_job_name VARCHAR(100) NOT NULL UNIQUE,
    ej_job_type ENUM('EXTRACT', 'TRANSFORM', 'LOAD', 'FULL_ETL') NOT NULL,
    ej_source_system VARCHAR(50),
    ej_target_table VARCHAR(50),
    ej_schedule_cron VARCHAR(50),
    ej_dependencies TEXT, -- JSON array of job dependencies
    ej_config TEXT, -- JSON configuration
    ej_timeout_minutes INT DEFAULT 60,
    ej_retry_count INT DEFAULT 3,
    ej_active BOOLEAN DEFAULT TRUE,
    ej_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ej_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_etl_jobs_type (ej_job_type),
    INDEX idx_etl_jobs_active (ej_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ETL Job Executions
CREATE TABLE IF NOT EXISTS etl_job_executions (
    eje_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    eje_job_id INT NOT NULL,
    eje_batch_id INT NOT NULL,
    eje_execution_id VARCHAR(50) UNIQUE,
    eje_status ENUM('QUEUED', 'RUNNING', 'COMPLETED', 'FAILED', 'CANCELLED') DEFAULT 'QUEUED',
    eje_start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    eje_end_time TIMESTAMP,
    eje_duration_seconds INT,
    eje_records_read INT DEFAULT 0,
    eje_records_processed INT DEFAULT 0,
    eje_records_inserted INT DEFAULT 0,
    eje_records_updated INT DEFAULT 0,
    eje_records_deleted INT DEFAULT 0,
    eje_records_rejected INT DEFAULT 0,
    eje_bytes_processed BIGINT DEFAULT 0,
    eje_error_message TEXT,
    eje_log_file_path VARCHAR(255),
    eje_retry_attempt INT DEFAULT 0,
    FOREIGN KEY (eje_job_id) REFERENCES etl_jobs(ej_id),
    FOREIGN KEY (eje_batch_id) REFERENCES batch_control(bc_id),
    INDEX idx_eje_job (eje_job_id),
    INDEX idx_eje_batch (eje_batch_id),
    INDEX idx_eje_status (eje_status),
    INDEX idx_eje_start_time (eje_start_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Incremental Load Control
CREATE TABLE IF NOT EXISTS incremental_load_control (
    ilc_id INT PRIMARY KEY AUTO_INCREMENT,
    ilc_table_name VARCHAR(50) NOT NULL UNIQUE,
    ilc_last_update_timestamp TIMESTAMP,
    ilc_last_processed_id BIGINT,
    ilc_watermark_column VARCHAR(50),
    ilc_load_type ENUM('FULL', 'INCREMENTAL', 'CDC') DEFAULT 'INCREMENTAL',
    ilc_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_ilc_table (ilc_table_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Data Lineage Tracking
CREATE TABLE IF NOT EXISTS data_lineage (
    dl_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    dl_source_system VARCHAR(50) NOT NULL,
    dl_source_table VARCHAR(50) NOT NULL,
    dl_source_column VARCHAR(50),
    dl_target_system VARCHAR(50) NOT NULL DEFAULT 'DATA_WAREHOUSE',
    dl_target_table VARCHAR(50) NOT NULL,
    dl_target_column VARCHAR(50),
    dl_transformation_logic TEXT,
    dl_job_name VARCHAR(100),
    dl_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dl_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_dl_source (dl_source_system, dl_source_table),
    INDEX idx_dl_target (dl_target_table),
    INDEX idx_dl_job (dl_job_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Error Quarantine Tables
CREATE TABLE IF NOT EXISTS error_quarantine (
    eq_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    eq_batch_id INT NOT NULL,
    eq_source_table VARCHAR(50) NOT NULL,
    eq_source_record_id BIGINT,
    eq_error_type VARCHAR(50),
    eq_error_message TEXT,
    eq_raw_data TEXT,
    eq_quarantined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    eq_resolved BOOLEAN DEFAULT FALSE,
    eq_resolved_at TIMESTAMP,
    eq_resolved_by VARCHAR(50),
    eq_resolution_notes TEXT,
    FOREIGN KEY (eq_batch_id) REFERENCES batch_control(bc_id),
    INDEX idx_eq_batch (eq_batch_id),
    INDEX idx_eq_source_table (eq_source_table),
    INDEX idx_eq_resolved (eq_resolved),
    INDEX idx_eq_quarantined_at (eq_quarantined_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Performance Metrics for ETL Operations
CREATE TABLE IF NOT EXISTS etl_performance_metrics (
    epm_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    epm_job_execution_id BIGINT NOT NULL,
    epm_metric_name VARCHAR(50) NOT NULL,
    epm_metric_value DECIMAL(15,6) NOT NULL,
    epm_metric_unit VARCHAR(20),
    epm_measured_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (epm_job_execution_id) REFERENCES etl_job_executions(eje_id),
    INDEX idx_epm_execution (epm_job_execution_id),
    INDEX idx_epm_metric (epm_metric_name),
    INDEX idx_epm_measured_at (epm_measured_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Data Validation Checksums
CREATE TABLE IF NOT EXISTS data_checksums (
    dc_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    dc_batch_id INT NOT NULL,
    dc_table_name VARCHAR(50) NOT NULL,
    dc_partition_key VARCHAR(100),
    dc_record_count BIGINT NOT NULL,
    dc_checksum_value VARCHAR(64), -- MD5 or SHA256
    dc_min_timestamp TIMESTAMP,
    dc_max_timestamp TIMESTAMP,
    dc_calculated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (dc_batch_id) REFERENCES batch_control(bc_id),
    INDEX idx_dc_batch (dc_batch_id),
    INDEX idx_dc_table (dc_table_name),
    INDEX idx_dc_calculated_at (dc_calculated_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- INDEXES FOR ETL PERFORMANCE
-- =============================================

-- Batch processing optimization
CREATE INDEX idx_batch_processing ON batch_control(bc_status, bc_phase, bc_batch_date);

-- Staging table processing
CREATE INDEX idx_staging_processing ON staging_customer(sc_batch_id, sc_record_status, sc_action_type);

-- Data quality monitoring
CREATE INDEX idx_dq_monitoring ON data_quality_results(dqres_batch_id, dqres_severity, dqres_resolved);

-- ETL job monitoring
CREATE INDEX idx_etl_monitoring ON etl_job_executions(eje_status, eje_start_time, eje_job_id);

-- Error analysis
CREATE INDEX idx_error_analysis ON error_quarantine(eq_batch_id, eq_error_type, eq_resolved);