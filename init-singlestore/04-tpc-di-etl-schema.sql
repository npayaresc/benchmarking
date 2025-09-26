-- SingleStore Optimized TPC-DI and TPC-DS Schema
-- Optimized for ETL operations and data integration

USE benchmark_db;

-- =============================================
-- TPC-DI SCHEMA (Data Integration Benchmark)
-- =============================================

-- DI Messages (COLUMNSTORE - append-only log)
CREATE TABLE IF NOT EXISTS di_messages (
    dm_id INT NOT NULL AUTO_INCREMENT,
    dm_date_sk INT NOT NULL,
    dm_time_sk INT NOT NULL,
    dm_message_source VARCHAR(30) NOT NULL,
    dm_message_text VARCHAR(500) NOT NULL,
    dm_message_type VARCHAR(10) NOT NULL,
    dm_message_data VARCHAR(200),
    PRIMARY KEY (dm_id),
    SHARD KEY (dm_date_sk),
    KEY (dm_date_sk, dm_time_sk) USING CLUSTERED COLUMNSTORE
) COLUMNSTORE;

-- Batch Control (ROWSTORE - active ETL management)
CREATE TABLE IF NOT EXISTS batch_control (
    bc_id INT NOT NULL AUTO_INCREMENT,
    bc_batch_number INT NOT NULL,
    bc_batch_date DATE NOT NULL,
    bc_status VARCHAR(20) DEFAULT 'RUNNING',
    bc_start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    bc_end_time TIMESTAMP NULL,
    bc_records_processed INT DEFAULT 0,
    bc_records_rejected INT DEFAULT 0,
    bc_phase VARCHAR(20) DEFAULT 'EXTRACT',
    PRIMARY KEY (bc_id),
    UNIQUE KEY uk_batch_number (bc_batch_number),
    SHARD KEY (bc_id),
    KEY idx_status_date (bc_status, bc_batch_date)
) ROWSTORE;

-- Staging Tables (ROWSTORE for ETL processing)

CREATE TABLE IF NOT EXISTS staging_customer (
    sc_id BIGINT NOT NULL AUTO_INCREMENT,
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
    sc_action_type CHAR(9),
    sc_action_ts TIMESTAMP,
    sc_record_status VARCHAR(20) DEFAULT 'PENDING',
    sc_error_message VARCHAR(500),
    sc_processed_at TIMESTAMP,
    PRIMARY KEY (sc_id),
    SHARD KEY (sc_batch_id, sc_id),
    KEY idx_batch_status (sc_batch_id, sc_record_status),
    KEY idx_customer_id (sc_customer_id)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS staging_account (
    sa_id BIGINT NOT NULL AUTO_INCREMENT,
    sa_batch_id INT NOT NULL,
    sa_account_id VARCHAR(20),
    sa_customer_id VARCHAR(20),
    sa_account_desc VARCHAR(100),
    sa_tax_status TINYINT,
    sa_broker_id VARCHAR(20),
    sa_action_type CHAR(9),
    sa_action_ts TIMESTAMP,
    sa_record_status VARCHAR(20) DEFAULT 'PENDING',
    sa_error_message VARCHAR(500),
    sa_processed_at TIMESTAMP,
    PRIMARY KEY (sa_id),
    SHARD KEY (sa_batch_id, sa_id),
    KEY idx_batch_status (sa_batch_id, sa_record_status),
    KEY idx_customer (sa_customer_id)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS staging_trade (
    st_id BIGINT NOT NULL AUTO_INCREMENT,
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
    st_record_status VARCHAR(20) DEFAULT 'PENDING',
    st_error_message VARCHAR(500),
    st_processed_at TIMESTAMP,
    PRIMARY KEY (st_id),
    SHARD KEY (st_batch_id, st_id),
    KEY idx_batch_status (st_batch_id, st_record_status),
    KEY idx_symbol (st_symbol),
    KEY idx_account (st_account_id)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS staging_cash_transaction (
    sct_id BIGINT NOT NULL AUTO_INCREMENT,
    sct_batch_id INT NOT NULL,
    sct_trade_id VARCHAR(20),
    sct_cash_transaction_dts TIMESTAMP,
    sct_cash_transaction_amount DECIMAL(10,2),
    sct_cash_transaction_name VARCHAR(100),
    sct_record_status VARCHAR(20) DEFAULT 'PENDING',
    sct_error_message VARCHAR(500),
    sct_processed_at TIMESTAMP,
    PRIMARY KEY (sct_id),
    SHARD KEY (sct_batch_id, sct_id),
    KEY idx_batch_status (sct_batch_id, sct_record_status)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS staging_holding (
    sh_id BIGINT NOT NULL AUTO_INCREMENT,
    sh_batch_id INT NOT NULL,
    sh_trade_id VARCHAR(20),
    sh_account_id VARCHAR(20),
    sh_symbol VARCHAR(15),
    sh_trade_dts TIMESTAMP,
    sh_price DECIMAL(8,2),
    sh_quantity INT,
    sh_record_status VARCHAR(20) DEFAULT 'PENDING',
    sh_error_message VARCHAR(500),
    sh_processed_at TIMESTAMP,
    PRIMARY KEY (sh_id),
    SHARD KEY (sh_batch_id, sh_id),
    KEY idx_batch_status (sh_batch_id, sh_record_status)
) ROWSTORE;

-- Data Quality Tables

CREATE TABLE IF NOT EXISTS data_quality_rules (
    dqr_id INT NOT NULL AUTO_INCREMENT,
    dqr_name VARCHAR(100) NOT NULL,
    dqr_table_name VARCHAR(50) NOT NULL,
    dqr_column_name VARCHAR(50),
    dqr_rule_type VARCHAR(20) NOT NULL,
    dqr_rule_definition TEXT NOT NULL,
    dqr_severity VARCHAR(10) DEFAULT 'ERROR',
    dqr_active BOOLEAN DEFAULT TRUE,
    dqr_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dqr_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (dqr_id),
    SHARD KEY (dqr_id),
    KEY idx_table_active (dqr_table_name, dqr_active)
) ROWSTORE;

-- Data Quality Results (COLUMNSTORE - historical analysis)
CREATE TABLE IF NOT EXISTS data_quality_results (
    dqres_id BIGINT NOT NULL AUTO_INCREMENT,
    dqres_batch_id INT NOT NULL,
    dqres_rule_id INT NOT NULL,
    dqres_table_name VARCHAR(50) NOT NULL,
    dqres_record_id BIGINT,
    dqres_column_name VARCHAR(50),
    dqres_failed_value VARCHAR(500),
    dqres_error_message VARCHAR(500),
    dqres_severity VARCHAR(10) NOT NULL,
    dqres_found_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dqres_resolved BOOLEAN DEFAULT FALSE,
    dqres_resolved_at TIMESTAMP,
    PRIMARY KEY (dqres_id),
    SHARD KEY (dqres_batch_id, dqres_id),
    KEY (dqres_found_at, dqres_batch_id) USING CLUSTERED COLUMNSTORE
) COLUMNSTORE;

-- ETL Jobs Management

CREATE TABLE IF NOT EXISTS etl_jobs (
    ej_id INT NOT NULL AUTO_INCREMENT,
    ej_job_name VARCHAR(100) NOT NULL,
    ej_job_type VARCHAR(20) NOT NULL,
    ej_source_system VARCHAR(50),
    ej_target_table VARCHAR(50),
    ej_schedule_cron VARCHAR(50),
    ej_dependencies TEXT,
    ej_config TEXT,
    ej_timeout_minutes INT DEFAULT 60,
    ej_retry_count INT DEFAULT 3,
    ej_active BOOLEAN DEFAULT TRUE,
    ej_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ej_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (ej_id),
    UNIQUE KEY uk_job_name (ej_job_name),
    SHARD KEY (ej_id),
    KEY idx_type_active (ej_job_type, ej_active)
) ROWSTORE;

-- ETL Job Executions (COLUMNSTORE - performance metrics)
CREATE TABLE IF NOT EXISTS etl_job_executions (
    eje_id BIGINT NOT NULL AUTO_INCREMENT,
    eje_job_id INT NOT NULL,
    eje_batch_id INT NOT NULL,
    eje_execution_id VARCHAR(50),
    eje_status VARCHAR(20) DEFAULT 'QUEUED',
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
    PRIMARY KEY (eje_id),
    UNIQUE KEY uk_execution_id (eje_execution_id),
    SHARD KEY (eje_batch_id, eje_id),
    KEY (eje_start_time, eje_job_id) USING CLUSTERED COLUMNSTORE
) COLUMNSTORE;

CREATE TABLE IF NOT EXISTS incremental_load_control (
    ilc_id INT NOT NULL AUTO_INCREMENT,
    ilc_table_name VARCHAR(50) NOT NULL,
    ilc_last_update_timestamp TIMESTAMP,
    ilc_last_processed_id BIGINT,
    ilc_watermark_column VARCHAR(50),
    ilc_load_type VARCHAR(20) DEFAULT 'INCREMENTAL',
    ilc_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (ilc_id),
    UNIQUE KEY uk_table_name (ilc_table_name),
    SHARD KEY (ilc_id)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS data_lineage (
    dl_id BIGINT NOT NULL AUTO_INCREMENT,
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
    PRIMARY KEY (dl_id),
    SHARD KEY (dl_id),
    KEY idx_source (dl_source_system, dl_source_table),
    KEY idx_target (dl_target_table)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS error_quarantine (
    eq_id BIGINT NOT NULL AUTO_INCREMENT,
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
    PRIMARY KEY (eq_id),
    SHARD KEY (eq_batch_id, eq_id),
    KEY idx_batch_resolved (eq_batch_id, eq_resolved),
    KEY idx_quarantined (eq_quarantined_at)
) ROWSTORE;

-- Performance Metrics (COLUMNSTORE for analytics)
CREATE TABLE IF NOT EXISTS etl_performance_metrics (
    epm_id BIGINT NOT NULL AUTO_INCREMENT,
    epm_job_execution_id BIGINT NOT NULL,
    epm_metric_name VARCHAR(50) NOT NULL,
    epm_metric_value DECIMAL(15,6) NOT NULL,
    epm_metric_unit VARCHAR(20),
    epm_measured_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (epm_id),
    SHARD KEY (epm_job_execution_id, epm_measured_at),
    KEY (epm_measured_at, epm_metric_name) USING CLUSTERED COLUMNSTORE
) COLUMNSTORE;

CREATE TABLE IF NOT EXISTS data_checksums (
    dc_id BIGINT NOT NULL AUTO_INCREMENT,
    dc_batch_id INT NOT NULL,
    dc_table_name VARCHAR(50) NOT NULL,
    dc_partition_key VARCHAR(100),
    dc_record_count BIGINT NOT NULL,
    dc_checksum_value VARCHAR(64),
    dc_min_timestamp TIMESTAMP,
    dc_max_timestamp TIMESTAMP,
    dc_calculated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (dc_id),
    SHARD KEY (dc_batch_id, dc_id),
    KEY idx_table_calculated (dc_table_name, dc_calculated_at)
) ROWSTORE;

-- =============================================
-- TPC-DS Additional Tables (Decision Support)
-- =============================================

CREATE TABLE IF NOT EXISTS store (
    s_store_sk INT NOT NULL,
    s_store_id VARCHAR(16) NOT NULL,
    s_store_name VARCHAR(50),
    s_company_id INT,
    s_street_number VARCHAR(10),
    s_street_name VARCHAR(60),
    s_city VARCHAR(60),
    s_county VARCHAR(30),
    s_state VARCHAR(2),
    s_zip VARCHAR(10),
    PRIMARY KEY (s_store_sk),
    SHARD KEY (s_store_sk)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS store_sales (
    ss_sold_date_sk INT,
    ss_sold_time_sk INT,
    ss_item_sk INT NOT NULL,
    ss_customer_sk INT,
    ss_store_sk INT,
    ss_quantity INT,
    ss_sales_price DECIMAL(7,2),
    ss_net_paid DECIMAL(7,2),
    ss_net_profit DECIMAL(7,2),
    SHARD KEY (ss_store_sk, ss_sold_date_sk),
    KEY (ss_sold_date_sk, ss_store_sk) USING CLUSTERED COLUMNSTORE
) COLUMNSTORE;

CREATE TABLE IF NOT EXISTS item (
    i_item_sk INT NOT NULL,
    i_item_id VARCHAR(16) NOT NULL,
    i_brand VARCHAR(50),
    i_category VARCHAR(50),
    i_class VARCHAR(50),
    i_current_price DECIMAL(7,2),
    PRIMARY KEY (i_item_sk),
    SHARD KEY (i_item_sk),
    KEY idx_category (i_category)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS date_dim (
    d_date_sk INT NOT NULL,
    d_date_id VARCHAR(16) NOT NULL,
    d_date DATE NOT NULL,
    d_month INT,
    d_year INT,
    d_quarter INT,
    PRIMARY KEY (d_date_sk),
    SHARD KEY (d_date_sk),
    KEY idx_date (d_date)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS customer_demographics (
    cd_demo_sk INT NOT NULL,
    cd_gender CHAR(1),
    cd_marital_status CHAR(1),
    cd_education_status VARCHAR(20),
    cd_purchase_estimate INT,
    cd_credit_rating VARCHAR(10),
    PRIMARY KEY (cd_demo_sk),
    SHARD KEY (cd_demo_sk)
) ROWSTORE;

-- =============================================
-- TPC-E Additional Tables (Trading)
-- =============================================

CREATE TABLE IF NOT EXISTS trade (
    t_id BIGINT NOT NULL AUTO_INCREMENT,
    t_dts TIMESTAMP NOT NULL,
    t_st_id VARCHAR(4) NOT NULL,
    t_tt_id VARCHAR(4) NOT NULL,
    t_is_cash BOOLEAN NOT NULL,
    t_s_symb VARCHAR(15) NOT NULL,
    t_qty INT NOT NULL,
    t_trade_price DECIMAL(8,2) NOT NULL,
    t_ca_id BIGINT NOT NULL,
    PRIMARY KEY (t_id),
    SHARD KEY (t_ca_id, t_id),
    KEY idx_symbol_dts (t_s_symb, t_dts),
    KEY idx_account (t_ca_id)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS customer_account (
    ca_id BIGINT NOT NULL AUTO_INCREMENT,
    ca_c_id INT NOT NULL,
    ca_name VARCHAR(50),
    ca_tax_st TINYINT NOT NULL,
    ca_bal DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (ca_id),
    SHARD KEY (ca_c_id, ca_id),
    KEY idx_customer (ca_c_id)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS last_trade (
    lt_s_symb VARCHAR(15) NOT NULL,
    lt_dts TIMESTAMP NOT NULL,
    lt_price DECIMAL(8,2) NOT NULL,
    lt_open_price DECIMAL(8,2) NOT NULL,
    lt_vol BIGINT NOT NULL,
    PRIMARY KEY (lt_s_symb),
    SHARD KEY (lt_s_symb)
) ROWSTORE;