USE benchmark_db;

-- =============================================
-- TPC-C ADDITIONAL TABLES
-- =============================================

-- Warehouse table (TPC-C)
CREATE TABLE IF NOT EXISTS warehouses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    street_1 VARCHAR(100),
    street_2 VARCHAR(100),
    city VARCHAR(50),
    state CHAR(2),
    zip VARCHAR(10),
    tax DECIMAL(4,4),
    ytd_balance DECIMAL(12,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_warehouse_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- District table (TPC-C)
CREATE TABLE IF NOT EXISTS districts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    warehouse_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    street_1 VARCHAR(100),
    street_2 VARCHAR(100),
    city VARCHAR(50),
    state CHAR(2),
    zip VARCHAR(10),
    tax DECIMAL(4,4),
    ytd_balance DECIMAL(12,2) DEFAULT 0,
    next_order_id INT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE CASCADE,
    INDEX idx_district_warehouse (warehouse_id),
    UNIQUE KEY uk_warehouse_district (warehouse_id, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Enhanced customers table (replacing users for TPC-C compliance)
CREATE TABLE IF NOT EXISTS customers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    warehouse_id INT NOT NULL,
    district_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    last_name VARCHAR(50) NOT NULL,
    street_1 VARCHAR(100),
    street_2 VARCHAR(100),
    city VARCHAR(50),
    state CHAR(2),
    zip VARCHAR(10),
    phone VARCHAR(20),
    email VARCHAR(100),
    credit CHAR(2) DEFAULT 'GC', -- GC=good credit, BC=bad credit
    credit_limit DECIMAL(12,2) DEFAULT 50000.00,
    discount DECIMAL(4,4) DEFAULT 0,
    balance DECIMAL(12,2) DEFAULT 0,
    ytd_payment DECIMAL(12,2) DEFAULT 0,
    payment_count INT DEFAULT 0,
    delivery_count INT DEFAULT 0,
    data TEXT, -- Additional customer data
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE CASCADE,
    FOREIGN KEY (district_id) REFERENCES districts(id) ON DELETE CASCADE,
    INDEX idx_customer_warehouse_district (warehouse_id, district_id),
    INDEX idx_customer_last_name (last_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Stock table (inventory per warehouse)
CREATE TABLE IF NOT EXISTS stock (
    id INT PRIMARY KEY AUTO_INCREMENT,
    warehouse_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    dist_01 VARCHAR(24), -- District-specific info
    dist_02 VARCHAR(24),
    dist_03 VARCHAR(24),
    dist_04 VARCHAR(24),
    dist_05 VARCHAR(24),
    dist_06 VARCHAR(24),
    dist_07 VARCHAR(24),
    dist_08 VARCHAR(24),
    dist_09 VARCHAR(24),
    dist_10 VARCHAR(24),
    ytd_orders INT DEFAULT 0,
    order_count INT DEFAULT 0,
    remote_count INT DEFAULT 0,
    data VARCHAR(500),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    UNIQUE KEY uk_warehouse_product (warehouse_id, product_id),
    INDEX idx_stock_warehouse (warehouse_id),
    INDEX idx_stock_product (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- History table (payment history)
CREATE TABLE IF NOT EXISTS history (
    id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    district_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    order_id INT,
    amount DECIMAL(10,2) NOT NULL,
    data VARCHAR(500),
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
    FOREIGN KEY (district_id) REFERENCES districts(id) ON DELETE CASCADE,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE CASCADE,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL,
    INDEX idx_history_customer (customer_id),
    INDEX idx_history_date (payment_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- New-Order table (pending deliveries)
CREATE TABLE IF NOT EXISTS new_orders (
    order_id INT PRIMARY KEY,
    district_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (district_id) REFERENCES districts(id) ON DELETE CASCADE,
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE CASCADE,
    INDEX idx_new_order_district_warehouse (district_id, warehouse_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- TPC-H ADDITIONAL TABLES
-- =============================================

-- Region table (TPC-H)
CREATE TABLE IF NOT EXISTS regions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(25) NOT NULL UNIQUE,
    comment VARCHAR(152),
    INDEX idx_region_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Nation table (TPC-H)
CREATE TABLE IF NOT EXISTS nations (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(25) NOT NULL UNIQUE,
    region_id INT NOT NULL,
    comment VARCHAR(152),
    FOREIGN KEY (region_id) REFERENCES regions(id) ON DELETE CASCADE,
    INDEX idx_nation_name (name),
    INDEX idx_nation_region (region_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Supplier table (TPC-H)
CREATE TABLE IF NOT EXISTS suppliers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    address VARCHAR(200),
    nation_id INT NOT NULL,
    phone VARCHAR(20),
    account_balance DECIMAL(12,2) DEFAULT 0,
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (nation_id) REFERENCES nations(id) ON DELETE CASCADE,
    INDEX idx_supplier_nation (nation_id),
    INDEX idx_supplier_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Part-Supplier relationship (TPC-H)
CREATE TABLE IF NOT EXISTS part_suppliers (
    part_id INT NOT NULL,
    supplier_id INT NOT NULL,
    availability INT NOT NULL DEFAULT 0,
    supply_cost DECIMAL(10,2) NOT NULL,
    comment VARCHAR(200),
    PRIMARY KEY (part_id, supplier_id),
    FOREIGN KEY (part_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE,
    INDEX idx_partsupp_part (part_id),
    INDEX idx_partsupp_supplier (supplier_id),
    INDEX idx_partsupp_cost (supply_cost)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Enhanced orders table with TPC columns
-- Note: Using ALTER TABLE with ADD COLUMN individually for MySQL compatibility
ALTER TABLE orders ADD COLUMN customer_id INT;
ALTER TABLE orders ADD COLUMN warehouse_id INT;
ALTER TABLE orders ADD COLUMN district_id INT;
ALTER TABLE orders ADD COLUMN carrier_id INT;
ALTER TABLE orders ADD COLUMN order_line_count INT DEFAULT 0;
ALTER TABLE orders ADD COLUMN all_local TINYINT DEFAULT 1;
ALTER TABLE orders ADD COLUMN entry_date TIMESTAMP NULL;
ALTER TABLE orders ADD COLUMN priority VARCHAR(15);
ALTER TABLE orders ADD COLUMN ship_priority INT;
ALTER TABLE orders ADD COLUMN comment VARCHAR(200);

-- Add foreign keys for new columns
ALTER TABLE orders
    ADD CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_orders_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_orders_district FOREIGN KEY (district_id) REFERENCES districts(id) ON DELETE CASCADE;

-- Enhanced order_items table with TPC columns
ALTER TABLE order_items ADD COLUMN warehouse_id INT;
ALTER TABLE order_items ADD COLUMN delivery_date TIMESTAMP NULL;
ALTER TABLE order_items ADD COLUMN amount DECIMAL(10,2);
ALTER TABLE order_items ADD COLUMN supplier_id INT;
ALTER TABLE order_items ADD COLUMN dist_info VARCHAR(24);

-- Add foreign keys for new columns
ALTER TABLE order_items
    ADD CONSTRAINT fk_orderitems_warehouse FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_orderitems_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE;

-- Enhanced products table with TPC-H attributes
ALTER TABLE products ADD COLUMN brand VARCHAR(50);
ALTER TABLE products ADD COLUMN type VARCHAR(50);
ALTER TABLE products ADD COLUMN size INT;
ALTER TABLE products ADD COLUMN container VARCHAR(20);
ALTER TABLE products ADD COLUMN retail_price DECIMAL(10,2);

-- =============================================
-- ADDITIONAL INDEXES FOR PERFORMANCE
-- =============================================

-- Composite indexes for common query patterns
CREATE INDEX idx_orders_composite ON orders(customer_id, warehouse_id, district_id, status);
CREATE INDEX idx_orders_date_status ON orders(order_date, status);
CREATE INDEX idx_orderitems_composite ON order_items(order_id, product_id, warehouse_id);
CREATE INDEX idx_stock_composite ON stock(warehouse_id, product_id, quantity);
CREATE INDEX idx_customer_composite ON customers(warehouse_id, district_id, last_name);

-- =============================================
-- INSERT SAMPLE DATA
-- =============================================

-- Insert regions
INSERT INTO regions (name, comment) VALUES
    ('AMERICA', 'North and South America'),
    ('EUROPE', 'European Union and surrounding areas'),
    ('ASIA', 'Asia Pacific region'),
    ('MIDDLE EAST', 'Middle East region'),
    ('AFRICA', 'African continent');

-- Insert nations
INSERT INTO nations (name, region_id) VALUES
    ('United States', 1),
    ('Canada', 1),
    ('Brazil', 1),
    ('United Kingdom', 2),
    ('Germany', 2),
    ('France', 2),
    ('China', 3),
    ('Japan', 3),
    ('India', 3),
    ('Saudi Arabia', 4),
    ('Egypt', 5),
    ('South Africa', 5);

-- Insert warehouses
INSERT INTO warehouses (name, street_1, city, state, zip, tax) VALUES
    ('Main Warehouse', '100 Industrial Blvd', 'Chicago', 'IL', '60601', 0.0750),
    ('East Coast Hub', '200 Port Street', 'Newark', 'NJ', '07102', 0.0625),
    ('West Coast Hub', '300 Pacific Ave', 'Los Angeles', 'CA', '90001', 0.0825);

-- Insert districts (3 per warehouse)
INSERT INTO districts (warehouse_id, name, street_1, city, state, zip, tax) VALUES
    (1, 'Chicago North', '101 N Michigan', 'Chicago', 'IL', '60601', 0.0750),
    (1, 'Chicago South', '102 S State', 'Chicago', 'IL', '60602', 0.0750),
    (1, 'Chicago West', '103 W Madison', 'Chicago', 'IL', '60603', 0.0750),
    (2, 'Newark Central', '201 Market St', 'Newark', 'NJ', '07102', 0.0625),
    (2, 'Newark Port', '202 Port Ave', 'Newark', 'NJ', '07103', 0.0625),
    (2, 'Newark Airport', '203 Aviation Blvd', 'Newark', 'NJ', '07104', 0.0625),
    (3, 'LA Downtown', '301 Spring St', 'Los Angeles', 'CA', '90001', 0.0825),
    (3, 'LA Harbor', '302 Harbor Blvd', 'Los Angeles', 'CA', '90002', 0.0825),
    (3, 'LA International', '303 Century Blvd', 'Los Angeles', 'CA', '90003', 0.0825);

-- Insert suppliers
INSERT INTO suppliers (name, address, nation_id, phone, account_balance) VALUES
    ('Global Electronics Inc', '500 Tech Drive', 1, '555-0100', 100000.00),
    ('Fashion Suppliers Ltd', '600 Fashion Ave', 2, '555-0200', 75000.00),
    ('Book Publishers Co', '700 Library St', 1, '555-0300', 50000.00),
    ('Sports Equipment Mfg', '800 Athletic Way', 3, '555-0400', 85000.00),
    ('Premium Goods International', '900 Luxury Ln', 2, '555-0500', 125000.00);

-- Insert customers (sample set)
INSERT INTO customers (warehouse_id, district_id, first_name, middle_name, last_name, street_1, city, state, zip, phone, email, credit_limit, balance) VALUES
    (1, 1, 'John', 'A', 'Smith', '123 Main St', 'Chicago', 'IL', '60601', '555-1001', 'john.smith@example.com', 50000, 0),
    (1, 1, 'Jane', 'B', 'Doe', '124 Oak Ave', 'Chicago', 'IL', '60601', '555-1002', 'jane.doe@example.com', 75000, 0),
    (1, 2, 'Robert', 'C', 'Johnson', '125 Elm St', 'Chicago', 'IL', '60602', '555-1003', 'robert.j@example.com', 60000, 0),
    (2, 4, 'Maria', 'D', 'Garcia', '226 Pine St', 'Newark', 'NJ', '07102', '555-2001', 'maria.g@example.com', 55000, 0),
    (2, 5, 'James', 'E', 'Wilson', '227 Cedar Ave', 'Newark', 'NJ', '07103', '555-2002', 'james.w@example.com', 80000, 0),
    (3, 7, 'Patricia', 'F', 'Brown', '328 Maple Dr', 'Los Angeles', 'CA', '90001', '555-3001', 'patricia.b@example.com', 65000, 0),
    (3, 8, 'Michael', 'G', 'Davis', '329 Birch Ln', 'Los Angeles', 'CA', '90002', '555-3002', 'michael.d@example.com', 70000, 0),
    (3, 9, 'Linda', 'H', 'Martinez', '330 Spruce Way', 'Los Angeles', 'CA', '90003', '555-3003', 'linda.m@example.com', 45000, 0);

-- Initialize stock for each warehouse-product combination
INSERT INTO stock (warehouse_id, product_id, quantity, ytd_orders, order_count)
SELECT w.id, p.id, FLOOR(RAND() * 1000) + 100, 0, 0
FROM warehouses w
CROSS JOIN products p;

-- Add part-supplier relationships
INSERT INTO part_suppliers (part_id, supplier_id, availability, supply_cost)
SELECT p.id, s.id, FLOOR(RAND() * 500) + 50, p.price * (0.5 + RAND() * 0.3)
FROM products p
CROSS JOIN suppliers s
WHERE RAND() < 0.6; -- Not all products from all suppliers

-- Update products with additional TPC-H attributes
UPDATE products SET
    brand = CONCAT('Brand', CHAR(65 + FLOOR(RAND() * 26))),
    type = CASE FLOOR(RAND() * 4)
        WHEN 0 THEN 'STANDARD'
        WHEN 1 THEN 'PREMIUM'
        WHEN 2 THEN 'ECONOMY'
        ELSE 'DELUXE'
    END,
    size = FLOOR(RAND() * 50) + 1,
    container = CASE FLOOR(RAND() * 4)
        WHEN 0 THEN 'BOX'
        WHEN 1 THEN 'BAG'
        WHEN 2 THEN 'CASE'
        ELSE 'PACK'
    END,
    retail_price = price * (1.2 + RAND() * 0.3);