USE benchmark_db;

-- =============================================
-- TPC-IoT SCHEMA (Internet of Things Benchmark)
-- Time-series data, sensor readings, edge computing
-- =============================================

-- Device Types
CREATE TABLE IF NOT EXISTS device_types (
    dt_id INT PRIMARY KEY AUTO_INCREMENT,
    dt_name VARCHAR(50) NOT NULL,
    dt_manufacturer VARCHAR(50),
    dt_model VARCHAR(50),
    dt_category VARCHAR(30), -- 'sensor', 'actuator', 'gateway', 'controller'
    dt_power_consumption DECIMAL(8,3), -- watts
    dt_data_rate INT, -- measurements per minute
    dt_range_meters INT,
    dt_accuracy_percent DECIMAL(5,2),
    dt_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_device_types_category (dt_category),
    INDEX idx_device_types_manufacturer (dt_manufacturer)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Locations (Buildings, Floors, Rooms)
CREATE TABLE IF NOT EXISTS locations (
    loc_id INT PRIMARY KEY AUTO_INCREMENT,
    loc_parent_id INT,
    loc_name VARCHAR(100) NOT NULL,
    loc_type ENUM('building', 'floor', 'room', 'zone', 'outdoor') NOT NULL,
    loc_address VARCHAR(200),
    loc_city VARCHAR(50),
    loc_state VARCHAR(50),
    loc_country VARCHAR(50),
    loc_latitude DECIMAL(10,8),
    loc_longitude DECIMAL(11,8),
    loc_area_sqm DECIMAL(10,2),
    loc_capacity INT,
    loc_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (loc_parent_id) REFERENCES locations(loc_id),
    INDEX idx_locations_type (loc_type),
    INDEX idx_locations_parent (loc_parent_id),
    INDEX idx_locations_geo (loc_latitude, loc_longitude)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Devices
CREATE TABLE IF NOT EXISTS devices (
    dev_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    dev_serial VARCHAR(50) NOT NULL UNIQUE,
    dev_type_id INT NOT NULL,
    dev_location_id INT NOT NULL,
    dev_name VARCHAR(100),
    dev_status ENUM('active', 'inactive', 'maintenance', 'error') DEFAULT 'active',
    dev_firmware_version VARCHAR(20),
    dev_last_seen TIMESTAMP,
    dev_battery_level DECIMAL(5,2), -- percentage
    dev_network_id VARCHAR(50), -- WiFi, LoRa, etc
    dev_installed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dev_warranty_expires DATE,
    FOREIGN KEY (dev_type_id) REFERENCES device_types(dt_id),
    FOREIGN KEY (dev_location_id) REFERENCES locations(loc_id),
    INDEX idx_devices_type (dev_type_id),
    INDEX idx_devices_location (dev_location_id),
    INDEX idx_devices_status (dev_status),
    INDEX idx_devices_last_seen (dev_last_seen)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Sensor Data (Time-series - partitioned by date)
CREATE TABLE IF NOT EXISTS sensor_data (
    sd_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    sd_device_id BIGINT NOT NULL,
    sd_timestamp TIMESTAMP(3) NOT NULL, -- millisecond precision
    sd_metric_type VARCHAR(30) NOT NULL, -- 'temperature', 'humidity', 'pressure', etc
    sd_value DECIMAL(15,6) NOT NULL,
    sd_unit VARCHAR(10), -- 'C', 'F', '%', 'Pa', 'lux', etc
    sd_quality ENUM('good', 'poor', 'bad', 'missing') DEFAULT 'good',
    sd_batch_id VARCHAR(50), -- for batch processing
    sd_edge_processed BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (sd_device_id) REFERENCES devices(dev_id),
    INDEX idx_sensor_data_device_time (sd_device_id, sd_timestamp),
    INDEX idx_sensor_data_metric (sd_metric_type),
    INDEX idx_sensor_data_timestamp (sd_timestamp),
    INDEX idx_sensor_data_batch (sd_batch_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Device Events (Alerts, Maintenance, etc)
CREATE TABLE IF NOT EXISTS device_events (
    de_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    de_device_id BIGINT NOT NULL,
    de_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    de_event_type VARCHAR(50) NOT NULL, -- 'alert', 'maintenance', 'config_change', etc
    de_severity ENUM('low', 'medium', 'high', 'critical') DEFAULT 'medium',
    de_message TEXT,
    de_resolved BOOLEAN DEFAULT FALSE,
    de_resolved_at TIMESTAMP NULL,
    de_resolved_by VARCHAR(50),
    FOREIGN KEY (de_device_id) REFERENCES devices(dev_id),
    INDEX idx_device_events_device (de_device_id),
    INDEX idx_device_events_timestamp (de_timestamp),
    INDEX idx_device_events_type (de_event_type),
    INDEX idx_device_events_severity (de_severity),
    INDEX idx_device_events_resolved (de_resolved)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Edge Gateways
CREATE TABLE IF NOT EXISTS edge_gateways (
    eg_id INT PRIMARY KEY AUTO_INCREMENT,
    eg_serial VARCHAR(50) NOT NULL UNIQUE,
    eg_location_id INT NOT NULL,
    eg_name VARCHAR(100),
    eg_ip_address VARCHAR(15),
    eg_mac_address CHAR(17),
    eg_status ENUM('online', 'offline', 'maintenance') DEFAULT 'online',
    eg_cpu_usage DECIMAL(5,2), -- percentage
    eg_memory_usage DECIMAL(5,2), -- percentage
    eg_storage_usage DECIMAL(5,2), -- percentage
    eg_temperature DECIMAL(5,2), -- celsius
    eg_uptime_hours INT DEFAULT 0,
    eg_last_heartbeat TIMESTAMP,
    eg_software_version VARCHAR(20),
    FOREIGN KEY (eg_location_id) REFERENCES locations(loc_id),
    INDEX idx_edge_gateways_location (eg_location_id),
    INDEX idx_edge_gateways_status (eg_status),
    INDEX idx_edge_gateways_heartbeat (eg_last_heartbeat)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Device Gateway Mapping
CREATE TABLE IF NOT EXISTS device_gateway_mapping (
    dgm_device_id BIGINT NOT NULL,
    dgm_gateway_id INT NOT NULL,
    dgm_connected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dgm_signal_strength DECIMAL(5,2), -- dBm or percentage
    dgm_last_communication TIMESTAMP,
    PRIMARY KEY (dgm_device_id, dgm_gateway_id),
    FOREIGN KEY (dgm_device_id) REFERENCES devices(dev_id),
    FOREIGN KEY (dgm_gateway_id) REFERENCES edge_gateways(eg_id),
    INDEX idx_dgm_gateway (dgm_gateway_id),
    INDEX idx_dgm_last_comm (dgm_last_communication)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Aggregated Metrics (Pre-computed for performance)
CREATE TABLE IF NOT EXISTS aggregated_metrics (
    am_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    am_device_id BIGINT NOT NULL,
    am_metric_type VARCHAR(30) NOT NULL,
    am_time_window ENUM('1min', '5min', '15min', '1hour', '1day') NOT NULL,
    am_timestamp TIMESTAMP NOT NULL,
    am_min_value DECIMAL(15,6),
    am_max_value DECIMAL(15,6),
    am_avg_value DECIMAL(15,6),
    am_sum_value DECIMAL(15,6),
    am_count INT,
    am_stddev DECIMAL(15,6),
    am_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (am_device_id) REFERENCES devices(dev_id),
    UNIQUE KEY uk_aggregated_metrics (am_device_id, am_metric_type, am_time_window, am_timestamp),
    INDEX idx_am_device_metric_time (am_device_id, am_metric_type, am_timestamp),
    INDEX idx_am_timestamp (am_timestamp)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Rules Engine
CREATE TABLE IF NOT EXISTS rules (
    r_id INT PRIMARY KEY AUTO_INCREMENT,
    r_name VARCHAR(100) NOT NULL,
    r_description TEXT,
    r_device_type_id INT,
    r_location_id INT,
    r_metric_type VARCHAR(30),
    r_condition VARCHAR(200), -- JSON or SQL-like condition
    r_threshold_min DECIMAL(15,6),
    r_threshold_max DECIMAL(15,6),
    r_action VARCHAR(100), -- 'alert', 'email', 'webhook', 'control'
    r_action_params TEXT, -- JSON parameters
    r_active BOOLEAN DEFAULT TRUE,
    r_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    r_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (r_device_type_id) REFERENCES device_types(dt_id),
    FOREIGN KEY (r_location_id) REFERENCES locations(loc_id),
    INDEX idx_rules_device_type (r_device_type_id),
    INDEX idx_rules_location (r_location_id),
    INDEX idx_rules_metric (r_metric_type),
    INDEX idx_rules_active (r_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Rule Executions (Log of rule triggers)
CREATE TABLE IF NOT EXISTS rule_executions (
    re_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    re_rule_id INT NOT NULL,
    re_device_id BIGINT NOT NULL,
    re_triggered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    re_trigger_value DECIMAL(15,6),
    re_action_taken VARCHAR(100),
    re_success BOOLEAN,
    re_error_message TEXT,
    re_execution_time_ms INT,
    FOREIGN KEY (re_rule_id) REFERENCES rules(r_id),
    FOREIGN KEY (re_device_id) REFERENCES devices(dev_id),
    INDEX idx_rule_executions_rule (re_rule_id),
    INDEX idx_rule_executions_device (re_device_id),
    INDEX idx_rule_executions_timestamp (re_triggered_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Data Streams (for real-time processing)
CREATE TABLE IF NOT EXISTS data_streams (
    ds_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    ds_name VARCHAR(100) NOT NULL,
    ds_source_type ENUM('device', 'gateway', 'external_api', 'batch') NOT NULL,
    ds_format ENUM('json', 'csv', 'binary', 'mqtt', 'websocket') NOT NULL,
    ds_endpoint VARCHAR(255),
    ds_active BOOLEAN DEFAULT TRUE,
    ds_last_processed TIMESTAMP,
    ds_records_processed BIGINT DEFAULT 0,
    ds_errors_count INT DEFAULT 0,
    ds_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_data_streams_active (ds_active),
    INDEX idx_data_streams_last_processed (ds_last_processed)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Stream Processing Jobs
CREATE TABLE IF NOT EXISTS stream_jobs (
    sj_id INT PRIMARY KEY AUTO_INCREMENT,
    sj_name VARCHAR(100) NOT NULL,
    sj_stream_id BIGINT NOT NULL,
    sj_job_type ENUM('aggregation', 'filtering', 'transformation', 'ml_inference') NOT NULL,
    sj_config TEXT, -- JSON configuration
    sj_status ENUM('running', 'stopped', 'error') DEFAULT 'stopped',
    sj_last_run TIMESTAMP,
    sj_next_run TIMESTAMP,
    sj_run_interval_minutes INT DEFAULT 1,
    sj_created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sj_stream_id) REFERENCES data_streams(ds_id),
    INDEX idx_stream_jobs_stream (sj_stream_id),
    INDEX idx_stream_jobs_status (sj_status),
    INDEX idx_stream_jobs_next_run (sj_next_run)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- PARTITIONING FOR TIME-SERIES DATA
-- =============================================

-- Partition sensor_data by month for better performance
-- ALTER TABLE sensor_data
-- PARTITION BY RANGE (YEAR(sd_timestamp) * 100 + MONTH(sd_timestamp)) (
--     PARTITION p202401 VALUES LESS THAN (202402),
--     PARTITION p202402 VALUES LESS THAN (202403),
--     PARTITION p202403 VALUES LESS THAN (202404),
--     -- Add more partitions as needed
--     PARTITION p_future VALUES LESS THAN MAXVALUE
-- );

-- =============================================
-- PERFORMANCE INDEXES FOR IOT WORKLOADS
-- =============================================

-- Time-series query optimization
CREATE INDEX idx_sensor_data_time_series ON sensor_data(sd_metric_type, sd_timestamp, sd_device_id);
CREATE INDEX idx_sensor_data_latest ON sensor_data(sd_device_id, sd_metric_type, sd_timestamp DESC);

-- Aggregation optimization
CREATE INDEX idx_aggregated_time_range ON aggregated_metrics(am_time_window, am_timestamp, am_device_id);

-- Real-time monitoring
CREATE INDEX idx_devices_monitoring ON devices(dev_status, dev_last_seen, dev_location_id);
CREATE INDEX idx_events_real_time ON device_events(de_resolved, de_severity, de_timestamp);

-- Edge computing optimization
CREATE INDEX idx_edge_processing ON sensor_data(sd_edge_processed, sd_timestamp);
CREATE INDEX idx_gateway_health ON edge_gateways(eg_status, eg_last_heartbeat);