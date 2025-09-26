-- SingleStore Optimized TPC-IoT Schema
-- Optimized for time-series data with COLUMNSTORE tables

USE benchmark_db;

-- =============================================
-- TPC-IoT SCHEMA (Internet of Things Benchmark)
-- =============================================

-- Device Types (ROWSTORE - small reference table)
CREATE TABLE IF NOT EXISTS device_types (
    dt_id INT NOT NULL AUTO_INCREMENT,
    dt_name VARCHAR(50) NOT NULL,
    dt_manufacturer VARCHAR(50),
    dt_model VARCHAR(50),
    dt_category VARCHAR(30),
    dt_power_consumption DECIMAL(8,3),
    dt_data_rate INT,
    dt_range_meters INT,
    dt_accuracy_percent DECIMAL(5,2),
    dt_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (dt_id),
    SHARD KEY (dt_id),
    KEY idx_category (dt_category)
) ROWSTORE;

-- Locations (ROWSTORE - hierarchical reference data)
CREATE TABLE IF NOT EXISTS locations (
    loc_id INT NOT NULL AUTO_INCREMENT,
    loc_parent_id INT,
    loc_name VARCHAR(100) NOT NULL,
    loc_type VARCHAR(20) NOT NULL,
    loc_address VARCHAR(200),
    loc_city VARCHAR(50),
    loc_state VARCHAR(50),
    loc_country VARCHAR(50),
    loc_latitude DECIMAL(10,8),
    loc_longitude DECIMAL(11,8),
    loc_area_sqm DECIMAL(10,2),
    loc_capacity INT,
    loc_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (loc_id),
    SHARD KEY (loc_id),
    KEY idx_parent (loc_parent_id),
    KEY idx_type (loc_type)
) ROWSTORE;

-- Devices (ROWSTORE - frequent status updates)
CREATE TABLE IF NOT EXISTS devices (
    dev_id BIGINT NOT NULL AUTO_INCREMENT,
    dev_serial VARCHAR(50) NOT NULL,
    dev_type_id INT NOT NULL,
    dev_location_id INT NOT NULL,
    dev_name VARCHAR(100),
    dev_status VARCHAR(20) DEFAULT 'active',
    dev_firmware_version VARCHAR(20),
    dev_last_seen TIMESTAMP,
    dev_battery_level DECIMAL(5,2),
    dev_network_id VARCHAR(50),
    dev_installed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dev_warranty_expires DATE,
    PRIMARY KEY (dev_id),
    SHARD KEY (dev_id),
    UNIQUE KEY uk_serial (dev_serial),
    KEY idx_type (dev_type_id),
    KEY idx_location (dev_location_id),
    KEY idx_status_lastseen (dev_status, dev_last_seen)
) ROWSTORE;

-- Sensor Data (COLUMNSTORE - massive time-series data)
-- SingleStore excels at this type of workload with columnstore
CREATE TABLE IF NOT EXISTS sensor_data (
    sd_id BIGINT NOT NULL AUTO_INCREMENT,
    sd_device_id BIGINT NOT NULL,
    sd_timestamp TIMESTAMP(6) NOT NULL,  -- Microsecond precision
    sd_metric_type VARCHAR(30) NOT NULL,
    sd_value DECIMAL(15,6) NOT NULL,
    sd_unit VARCHAR(10),
    sd_quality VARCHAR(10) DEFAULT 'good',
    sd_batch_id VARCHAR(50),
    sd_edge_processed BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (sd_id),
    SHARD KEY (sd_device_id, sd_timestamp),
    KEY (sd_timestamp, sd_device_id, sd_metric_type) USING CLUSTERED COLUMNSTORE,
    KEY idx_device_metric USING HASH (sd_device_id, sd_metric_type),
    KEY idx_batch USING HASH (sd_batch_id)
) COLUMNSTORE;

-- Device Events (COLUMNSTORE - time-series event log)
CREATE TABLE IF NOT EXISTS device_events (
    de_id BIGINT NOT NULL AUTO_INCREMENT,
    de_device_id BIGINT NOT NULL,
    de_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    de_event_type VARCHAR(50) NOT NULL,
    de_severity VARCHAR(10) DEFAULT 'medium',
    de_message TEXT,
    de_resolved BOOLEAN DEFAULT FALSE,
    de_resolved_at TIMESTAMP NULL,
    de_resolved_by VARCHAR(50),
    PRIMARY KEY (de_id),
    SHARD KEY (de_device_id, de_timestamp),
    KEY (de_timestamp, de_device_id) USING CLUSTERED COLUMNSTORE,
    KEY idx_severity_unresolved USING HASH (de_severity, de_resolved)
) COLUMNSTORE;

-- Edge Gateways (ROWSTORE - status monitoring)
CREATE TABLE IF NOT EXISTS edge_gateways (
    eg_id INT NOT NULL AUTO_INCREMENT,
    eg_serial VARCHAR(50) NOT NULL,
    eg_location_id INT NOT NULL,
    eg_name VARCHAR(100),
    eg_ip_address VARCHAR(15),
    eg_mac_address CHAR(17),
    eg_status VARCHAR(20) DEFAULT 'online',
    eg_cpu_usage DECIMAL(5,2),
    eg_memory_usage DECIMAL(5,2),
    eg_storage_usage DECIMAL(5,2),
    eg_temperature DECIMAL(5,2),
    eg_uptime_hours INT DEFAULT 0,
    eg_last_heartbeat TIMESTAMP,
    eg_software_version VARCHAR(20),
    PRIMARY KEY (eg_id),
    SHARD KEY (eg_id),
    UNIQUE KEY uk_serial (eg_serial),
    KEY idx_location (eg_location_id),
    KEY idx_status_heartbeat (eg_status, eg_last_heartbeat)
) ROWSTORE;

-- Aggregated Metrics (COLUMNSTORE - pre-computed analytics)
-- SingleStore's columnstore is perfect for this
CREATE TABLE IF NOT EXISTS aggregated_metrics (
    am_id BIGINT NOT NULL AUTO_INCREMENT,
    am_device_id BIGINT NOT NULL,
    am_metric_type VARCHAR(30) NOT NULL,
    am_time_window VARCHAR(10) NOT NULL,
    am_timestamp TIMESTAMP NOT NULL,
    am_min_value DECIMAL(15,6),
    am_max_value DECIMAL(15,6),
    am_avg_value DECIMAL(15,6),
    am_sum_value DECIMAL(15,6),
    am_count INT,
    am_stddev DECIMAL(15,6),
    am_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (am_id),
    SHARD KEY (am_device_id, am_timestamp),
    UNIQUE KEY uk_aggregated (am_device_id, am_metric_type, am_time_window, am_timestamp),
    KEY (am_timestamp, am_device_id, am_metric_type) USING CLUSTERED COLUMNSTORE
) COLUMNSTORE;

-- For other IoT tables (rules, data_streams, etc.)
-- Using ROWSTORE as they involve more transactional operations

CREATE TABLE IF NOT EXISTS device_gateway_mapping (
    dgm_device_id BIGINT NOT NULL,
    dgm_gateway_id INT NOT NULL,
    dgm_connected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dgm_signal_strength DECIMAL(5,2),
    dgm_last_communication TIMESTAMP,
    PRIMARY KEY (dgm_device_id, dgm_gateway_id),
    SHARD KEY (dgm_device_id),
    KEY idx_gateway (dgm_gateway_id)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS rules (
    r_id INT NOT NULL AUTO_INCREMENT,
    r_name VARCHAR(100) NOT NULL,
    r_description TEXT,
    r_device_type_id INT,
    r_location_id INT,
    r_metric_type VARCHAR(30),
    r_condition VARCHAR(200),
    r_threshold_min DECIMAL(15,6),
    r_threshold_max DECIMAL(15,6),
    r_action VARCHAR(100),
    r_action_params TEXT,
    r_active BOOLEAN DEFAULT TRUE,
    r_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    r_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (r_id),
    SHARD KEY (r_id),
    KEY idx_active_metric (r_active, r_metric_type)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS rule_executions (
    re_id BIGINT NOT NULL AUTO_INCREMENT,
    re_rule_id INT NOT NULL,
    re_device_id BIGINT NOT NULL,
    re_triggered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    re_trigger_value DECIMAL(15,6),
    re_action_taken VARCHAR(100),
    re_success BOOLEAN,
    re_error_message TEXT,
    re_execution_time_ms INT,
    PRIMARY KEY (re_id),
    SHARD KEY (re_device_id, re_triggered_at),
    KEY (re_triggered_at, re_rule_id) USING CLUSTERED COLUMNSTORE
) COLUMNSTORE;

CREATE TABLE IF NOT EXISTS data_streams (
    ds_id BIGINT NOT NULL AUTO_INCREMENT,
    ds_name VARCHAR(100) NOT NULL,
    ds_source_type VARCHAR(20) NOT NULL,
    ds_format VARCHAR(20) NOT NULL,
    ds_endpoint VARCHAR(255),
    ds_active BOOLEAN DEFAULT TRUE,
    ds_last_processed TIMESTAMP,
    ds_records_processed BIGINT DEFAULT 0,
    ds_errors_count INT DEFAULT 0,
    ds_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ds_id),
    SHARD KEY (ds_id),
    KEY idx_active_processed (ds_active, ds_last_processed)
) ROWSTORE;

CREATE TABLE IF NOT EXISTS stream_jobs (
    sj_id INT NOT NULL AUTO_INCREMENT,
    sj_name VARCHAR(100) NOT NULL,
    sj_stream_id BIGINT NOT NULL,
    sj_job_type VARCHAR(20) NOT NULL,
    sj_config TEXT,
    sj_status VARCHAR(10) DEFAULT 'stopped',
    sj_last_run TIMESTAMP,
    sj_next_run TIMESTAMP,
    sj_run_interval_minutes INT DEFAULT 1,
    sj_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (sj_id),
    SHARD KEY (sj_id),
    KEY idx_status_nextrun (sj_status, sj_next_run)
) ROWSTORE;