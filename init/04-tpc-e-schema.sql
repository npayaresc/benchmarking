USE benchmark_db;

-- =============================================
-- TPC-E SCHEMA (OLTP Evolution Benchmark)
-- Financial brokerage firm simulation
-- =============================================

-- Account Permission
CREATE TABLE IF NOT EXISTS account_permission (
    ap_ca_id BIGINT NOT NULL,
    ap_acl CHAR(4) NOT NULL,
    ap_tax_id CHAR(20),
    ap_l_name VARCHAR(30),
    ap_f_name VARCHAR(30),
    PRIMARY KEY (ap_ca_id, ap_acl)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Address
CREATE TABLE IF NOT EXISTS address (
    ad_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    ad_line1 VARCHAR(80),
    ad_line2 VARCHAR(80),
    ad_zc_code CHAR(12) NOT NULL,
    ad_ctry CHAR(80),
    INDEX idx_address_zip (ad_zc_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Broker
CREATE TABLE IF NOT EXISTS broker (
    b_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    b_st_id CHAR(4) NOT NULL,
    b_name VARCHAR(100) NOT NULL,
    b_num_trades INT NOT NULL,
    b_comm_total DECIMAL(12,2) NOT NULL,
    INDEX idx_broker_name (b_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Cash Transaction
CREATE TABLE IF NOT EXISTS cash_transaction (
    ct_t_id BIGINT NOT NULL,
    ct_dts TIMESTAMP NOT NULL,
    ct_amt DECIMAL(10,2) NOT NULL,
    ct_name VARCHAR(100),
    PRIMARY KEY (ct_t_id),
    INDEX idx_cash_transaction_dts (ct_dts)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Charge
CREATE TABLE IF NOT EXISTS charge (
    ch_tt_id CHAR(3) NOT NULL,
    ch_c_tier TINYINT NOT NULL,
    ch_chrg DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (ch_tt_id, ch_c_tier)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Commission Rate
CREATE TABLE IF NOT EXISTS commission_rate (
    cr_c_tier TINYINT NOT NULL,
    cr_tt_id CHAR(3) NOT NULL,
    cr_ex_id CHAR(6) NOT NULL,
    cr_from_qty INT NOT NULL,
    cr_to_qty INT NOT NULL,
    cr_rate DECIMAL(5,2) NOT NULL,
    PRIMARY KEY (cr_c_tier, cr_tt_id, cr_ex_id, cr_from_qty)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Company
CREATE TABLE IF NOT EXISTS company (
    co_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    co_st_id CHAR(4) NOT NULL,
    co_name VARCHAR(60) NOT NULL,
    co_in_id CHAR(2) NOT NULL,
    co_sp_rate CHAR(4),
    co_ceo VARCHAR(100),
    co_ad_id BIGINT NOT NULL,
    co_desc VARCHAR(150),
    co_open_date DATE NOT NULL,
    INDEX idx_company_name (co_name),
    INDEX idx_company_industry (co_in_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Company Competitor
CREATE TABLE IF NOT EXISTS company_competitor (
    cp_co_id BIGINT NOT NULL,
    cp_comp_co_id BIGINT NOT NULL,
    cp_in_id CHAR(2) NOT NULL,
    PRIMARY KEY (cp_co_id, cp_comp_co_id, cp_in_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Customer
CREATE TABLE IF NOT EXISTS tpc_customer (
    c_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    c_tax_id CHAR(20) NOT NULL,
    c_st_id CHAR(4) NOT NULL,
    c_l_name VARCHAR(30) NOT NULL,
    c_f_name VARCHAR(30) NOT NULL,
    c_m_name CHAR(1),
    c_gndr CHAR(1),
    c_tier TINYINT NOT NULL,
    c_dob DATE NOT NULL,
    c_ad_id BIGINT NOT NULL,
    c_ctry_1 CHAR(3),
    c_area_1 CHAR(3),
    c_local_1 CHAR(10),
    c_ext_1 CHAR(5),
    c_ctry_2 CHAR(3),
    c_area_2 CHAR(3),
    c_local_2 CHAR(10),
    c_ext_2 CHAR(5),
    c_ctry_3 CHAR(3),
    c_area_3 CHAR(3),
    c_local_3 CHAR(10),
    c_ext_3 CHAR(5),
    c_email_1 VARCHAR(50),
    c_email_2 VARCHAR(50),
    INDEX idx_tpc_customer_tax (c_tax_id),
    INDEX idx_tpc_customer_name (c_l_name, c_f_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Customer Account
CREATE TABLE IF NOT EXISTS customer_account (
    ca_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    ca_b_id BIGINT NOT NULL,
    ca_c_id BIGINT NOT NULL,
    ca_name VARCHAR(50),
    ca_tax_st TINYINT NOT NULL,
    ca_bal DECIMAL(12,2) NOT NULL,
    INDEX idx_customer_account_broker (ca_b_id),
    INDEX idx_customer_account_customer (ca_c_id),
    FOREIGN KEY (ca_b_id) REFERENCES broker(b_id),
    FOREIGN KEY (ca_c_id) REFERENCES tpc_customer(c_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Customer Taxrate
CREATE TABLE IF NOT EXISTS customer_taxrate (
    cx_tx_id CHAR(4) NOT NULL,
    cx_c_id BIGINT NOT NULL,
    PRIMARY KEY (cx_tx_id, cx_c_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Daily Market
CREATE TABLE IF NOT EXISTS daily_market (
    dm_date DATE NOT NULL,
    dm_s_symb CHAR(15) NOT NULL,
    dm_close DECIMAL(8,2) NOT NULL,
    dm_high DECIMAL(8,2) NOT NULL,
    dm_low DECIMAL(8,2) NOT NULL,
    dm_vol BIGINT NOT NULL,
    PRIMARY KEY (dm_date, dm_s_symb),
    INDEX idx_daily_market_symbol (dm_s_symb)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Exchange
CREATE TABLE IF NOT EXISTS exchange (
    ex_id CHAR(6) PRIMARY KEY,
    ex_name VARCHAR(100) NOT NULL,
    ex_num_symb INT NOT NULL,
    ex_open INT NOT NULL,
    ex_close INT NOT NULL,
    ex_desc VARCHAR(150),
    ex_ad_id BIGINT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Financial
CREATE TABLE IF NOT EXISTS financial (
    fi_co_id BIGINT NOT NULL,
    fi_year INT NOT NULL,
    fi_qtr TINYINT NOT NULL,
    fi_qtr_start_date DATE NOT NULL,
    fi_revenue DECIMAL(15,2) NOT NULL,
    fi_net_earn DECIMAL(15,2) NOT NULL,
    fi_basic_eps DECIMAL(10,2) NOT NULL,
    fi_dilut_eps DECIMAL(10,2) NOT NULL,
    fi_margin DECIMAL(10,2) NOT NULL,
    fi_inventory DECIMAL(15,2) NOT NULL,
    fi_assets DECIMAL(15,2) NOT NULL,
    fi_liability DECIMAL(15,2) NOT NULL,
    fi_out_basic BIGINT NOT NULL,
    fi_out_dilut BIGINT NOT NULL,
    PRIMARY KEY (fi_co_id, fi_year, fi_qtr),
    INDEX idx_financial_year (fi_year)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Holding
CREATE TABLE IF NOT EXISTS holding (
    h_t_id BIGINT NOT NULL,
    h_ca_id BIGINT NOT NULL,
    h_s_symb CHAR(15) NOT NULL,
    h_dts TIMESTAMP NOT NULL,
    h_price DECIMAL(8,2) NOT NULL,
    h_qty INT NOT NULL,
    PRIMARY KEY (h_t_id),
    INDEX idx_holding_account (h_ca_id),
    INDEX idx_holding_symbol (h_s_symb)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Holding History
CREATE TABLE IF NOT EXISTS holding_history (
    hh_h_t_id BIGINT NOT NULL,
    hh_t_id BIGINT NOT NULL,
    hh_before_qty INT NOT NULL,
    hh_after_qty INT NOT NULL,
    PRIMARY KEY (hh_h_t_id, hh_t_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Holding Summary
CREATE TABLE IF NOT EXISTS holding_summary (
    hs_ca_id BIGINT NOT NULL,
    hs_s_symb CHAR(15) NOT NULL,
    hs_qty INT NOT NULL,
    PRIMARY KEY (hs_ca_id, hs_s_symb)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Industry
CREATE TABLE IF NOT EXISTS industry (
    in_id CHAR(2) PRIMARY KEY,
    in_name VARCHAR(50) NOT NULL,
    in_sc_id CHAR(2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Last Trade
CREATE TABLE IF NOT EXISTS last_trade (
    lt_s_symb CHAR(15) PRIMARY KEY,
    lt_dts TIMESTAMP NOT NULL,
    lt_price DECIMAL(8,2) NOT NULL,
    lt_open_price DECIMAL(8,2) NOT NULL,
    lt_vol BIGINT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- News Item
CREATE TABLE IF NOT EXISTS news_item (
    ni_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    ni_headline VARCHAR(80) NOT NULL,
    ni_summary VARCHAR(255) NOT NULL,
    ni_item TEXT NOT NULL,
    ni_dts TIMESTAMP NOT NULL,
    ni_source VARCHAR(30) NOT NULL,
    ni_author VARCHAR(30),
    INDEX idx_news_item_dts (ni_dts)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- News X-ref
CREATE TABLE IF NOT EXISTS news_xref (
    nx_ni_id BIGINT NOT NULL,
    nx_co_id BIGINT NOT NULL,
    PRIMARY KEY (nx_ni_id, nx_co_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Sector
CREATE TABLE IF NOT EXISTS sector (
    sc_id CHAR(2) PRIMARY KEY,
    sc_name VARCHAR(30) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Security
CREATE TABLE IF NOT EXISTS security (
    s_symb CHAR(15) PRIMARY KEY,
    s_issue CHAR(6) NOT NULL,
    s_st_id CHAR(4) NOT NULL,
    s_name VARCHAR(70) NOT NULL,
    s_ex_id CHAR(6) NOT NULL,
    s_co_id BIGINT NOT NULL,
    s_num_out BIGINT NOT NULL,
    s_start_date DATE NOT NULL,
    s_exch_date DATE NOT NULL,
    s_pe DECIMAL(10,2) NOT NULL,
    s_52wk_high DECIMAL(8,2) NOT NULL,
    s_52wk_high_date DATE NOT NULL,
    s_52wk_low DECIMAL(8,2) NOT NULL,
    s_52wk_low_date DATE NOT NULL,
    s_dividend DECIMAL(10,2) NOT NULL,
    s_yield DECIMAL(5,2) NOT NULL,
    INDEX idx_security_company (s_co_id),
    INDEX idx_security_exchange (s_ex_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Settlement
CREATE TABLE IF NOT EXISTS settlement (
    se_t_id BIGINT PRIMARY KEY,
    se_cash_type VARCHAR(40) NOT NULL,
    se_cash_due_date DATE NOT NULL,
    se_amt DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Status Type
CREATE TABLE IF NOT EXISTS status_type (
    st_id CHAR(4) PRIMARY KEY,
    st_name CHAR(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Taxrate
CREATE TABLE IF NOT EXISTS taxrate (
    tx_id CHAR(4) PRIMARY KEY,
    tx_name VARCHAR(50) NOT NULL,
    tx_rate DECIMAL(6,5) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Trade
CREATE TABLE IF NOT EXISTS trade (
    t_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    t_dts TIMESTAMP NOT NULL,
    t_st_id CHAR(4) NOT NULL,
    t_tt_id CHAR(3) NOT NULL,
    t_is_cash BOOLEAN NOT NULL,
    t_s_symb CHAR(15) NOT NULL,
    t_qty INT NOT NULL,
    t_bid_price DECIMAL(8,2) NOT NULL,
    t_ca_id BIGINT NOT NULL,
    t_exec_name VARCHAR(64) NOT NULL,
    t_trade_price DECIMAL(8,2),
    t_chrg DECIMAL(10,2) NOT NULL,
    t_comm DECIMAL(10,2) NOT NULL,
    t_tax DECIMAL(10,2) NOT NULL,
    t_lifo BOOLEAN NOT NULL,
    INDEX idx_trade_dts (t_dts),
    INDEX idx_trade_account (t_ca_id),
    INDEX idx_trade_symbol (t_s_symb),
    FOREIGN KEY (t_ca_id) REFERENCES customer_account(ca_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Trade History
CREATE TABLE IF NOT EXISTS trade_history (
    th_t_id BIGINT NOT NULL,
    th_dts TIMESTAMP NOT NULL,
    th_st_id CHAR(4) NOT NULL,
    PRIMARY KEY (th_t_id, th_st_id),
    INDEX idx_trade_history_dts (th_dts)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Trade Request
CREATE TABLE IF NOT EXISTS trade_request (
    tr_t_id BIGINT PRIMARY KEY,
    tr_tt_id CHAR(3) NOT NULL,
    tr_s_symb CHAR(15) NOT NULL,
    tr_qty INT NOT NULL,
    tr_bid_price DECIMAL(8,2) NOT NULL,
    tr_b_id BIGINT NOT NULL,
    FOREIGN KEY (tr_b_id) REFERENCES broker(b_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Trade Type
CREATE TABLE IF NOT EXISTS trade_type (
    tt_id CHAR(3) PRIMARY KEY,
    tt_name CHAR(12) NOT NULL,
    tt_is_sell BOOLEAN NOT NULL,
    tt_is_mrkt BOOLEAN NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Watch Item
CREATE TABLE IF NOT EXISTS watch_item (
    wi_wl_id BIGINT NOT NULL,
    wi_s_symb CHAR(15) NOT NULL,
    PRIMARY KEY (wi_wl_id, wi_s_symb)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Watch List
CREATE TABLE IF NOT EXISTS watch_list (
    wl_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    wl_c_id BIGINT NOT NULL,
    wl_name VARCHAR(50),
    FOREIGN KEY (wl_c_id) REFERENCES tpc_customer(c_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Zip Code
CREATE TABLE IF NOT EXISTS zip_code (
    zc_code CHAR(12) PRIMARY KEY,
    zc_town VARCHAR(80) NOT NULL,
    zc_div VARCHAR(80) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- ADDITIONAL INDEXES FOR TPC-E PERFORMANCE
-- =============================================

-- Trade performance indexes
CREATE INDEX idx_trade_composite ON trade(t_ca_id, t_dts, t_st_id);
CREATE INDEX idx_trade_symbol_dts ON trade(t_s_symb, t_dts);

-- Customer account performance
CREATE INDEX idx_customer_account_composite ON customer_account(ca_c_id, ca_b_id);

-- Holding performance
CREATE INDEX idx_holding_composite ON holding(h_ca_id, h_s_symb, h_dts);

-- Daily market performance
CREATE INDEX idx_daily_market_composite ON daily_market(dm_s_symb, dm_date);