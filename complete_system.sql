-- E-commerce Store Relational Schema for MySQL
-- Single .sql file containing CREATE DATABASE and CREATE TABLE statements
-- Engine: InnoDB, Charset: utf8mb4

DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci;
USE ecommerce_db;

-- ---------------------------------------------------------
-- Customers: basic customer information
-- ---------------------------------------------------------
CREATE TABLE Customers (
    customer_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(30),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Addresses: one-to-many relationship: Customer -> Addresses
-- ---------------------------------------------------------
CREATE TABLE Addresses (
    address_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id INT UNSIGNED NOT NULL,
    label VARCHAR(50), -- e.g. 'Home', 'Work'
    street VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100) NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_addresses_customer FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Categories: hierarchical categories (self-referencing)
-- ---------------------------------------------------------
CREATE TABLE Categories (
    category_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    parent_id INT UNSIGNED NULL,
    name VARCHAR(150) NOT NULL,
    slug VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id)
        REFERENCES Categories(category_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Suppliers
-- ---------------------------------------------------------
CREATE TABLE Suppliers (
    supplier_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    contact_email VARCHAR(255),
    contact_phone VARCHAR(50),
    address TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Products
-- ---------------------------------------------------------
CREATE TABLE Products (
    product_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(64) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    short_description VARCHAR(512),
    description TEXT,
    price DECIMAL(12,2) NOT NULL CHECK (price >= 0),
    weight DECIMAL(8,3),
    dimensions VARCHAR(100),
    category_id INT UNSIGNED,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id)
        REFERENCES Categories(category_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- ProductImages: one-to-many Product -> ProductImages
-- ---------------------------------------------------------
CREATE TABLE ProductImages (
    image_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    image_url VARCHAR(2048) NOT NULL,
    alt_text VARCHAR(255),
    display_order INT UNSIGNED DEFAULT 0,
    CONSTRAINT fk_images_product FOREIGN KEY (product_id)
        REFERENCES Products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- ProductSuppliers: many-to-many between Products and Suppliers
-- ---------------------------------------------------------
CREATE TABLE ProductSuppliers (
    product_id INT UNSIGNED NOT NULL,
    supplier_id INT UNSIGNED NOT NULL,
    supplier_sku VARCHAR(128),
    lead_time_days INT UNSIGNED,
    PRIMARY KEY (product_id, supplier_id),
    CONSTRAINT fk_ps_product FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_ps_supplier FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Inventory: tracks stock per product (and optionally per lot/location)
-- ---------------------------------------------------------
CREATE TABLE Inventory (
    inventory_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    location VARCHAR(100) DEFAULT 'default',
    quantity INT NOT NULL DEFAULT 0,
    reserved INT NOT NULL DEFAULT 0,
    last_updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_inventory_product FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Orders: stores order-level info (one Order per customer per checkout event)
-- ---------------------------------------------------------
CREATE TABLE Orders (
    order_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id INT UNSIGNED NOT NULL,
    billing_address_id INT UNSIGNED,
    shipping_address_id INT UNSIGNED,
    order_total DECIMAL(12,2) NOT NULL CHECK (order_total >= 0),
    shipping_cost DECIMAL(12,2) NOT NULL DEFAULT 0,
    tax_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    order_status ENUM('pending','processing','shipped','delivered','cancelled','refunded') NOT NULL DEFAULT 'pending',
    placed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE RESTRICT,
    CONSTRAINT fk_orders_billing_addr FOREIGN KEY (billing_address_id) REFERENCES Addresses(address_id) ON DELETE SET NULL,
    CONSTRAINT fk_orders_shipping_addr FOREIGN KEY (shipping_address_id) REFERENCES Addresses(address_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- OrderItems: many items per order (composite PK: order_id + product_id + item_line)
-- ---------------------------------------------------------
CREATE TABLE OrderItems (
    order_id BIGINT UNSIGNED NOT NULL,
    line_item_id SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    product_id INT UNSIGNED NOT NULL,
    product_name_snapshot VARCHAR(255) NOT NULL,
    sku_snapshot VARCHAR(64) NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL CHECK (unit_price >= 0),
    quantity INT UNSIGNED NOT NULL CHECK (quantity > 0),
    item_total DECIMAL(12,2) NOT NULL CHECK (item_total >= 0),
    PRIMARY KEY (order_id, line_item_id),
    CONSTRAINT fk_orderitems_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_orderitems_product FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Payments
-- ---------------------------------------------------------
CREATE TABLE Payments (
    payment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT UNSIGNED NOT NULL,
    payment_method ENUM('card','paypal','bank_transfer','wallet') NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
    currency CHAR(3) NOT NULL DEFAULT 'USD',
    payment_status ENUM('initiated','completed','failed','refunded') NOT NULL DEFAULT 'initiated',
    transaction_reference VARCHAR(255),
    processed_at DATETIME,
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Shipments
-- ---------------------------------------------------------
CREATE TABLE Shipments (
    shipment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT UNSIGNED NOT NULL,
    shipped_at DATETIME,
    delivered_at DATETIME,
    carrier VARCHAR(100),
    tracking_number VARCHAR(255) UNIQUE,
    status ENUM('label_created','in_transit','out_for_delivery','delivered','exception') DEFAULT 'label_created',
    CONSTRAINT fk_shipments_order FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- ProductReviews: customers review products
-- ---------------------------------------------------------
CREATE TABLE ProductReviews (
    review_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    customer_id INT UNSIGNED NOT NULL,
    rating TINYINT UNSIGNED NOT NULL CHECK (rating BETWEEN 1 AND 5),
    title VARCHAR(255),
    body TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_reviews_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE,
    UNIQUE (product_id, customer_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- ShoppingCart and CartItems (optional, ephemeral storage)
-- ---------------------------------------------------------
CREATE TABLE ShoppingCarts (
    cart_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id INT UNSIGNED NOT NULL UNIQUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_cart_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE CartItems (
    cart_id BIGINT UNSIGNED NOT NULL,
    line_item_id SMALLINT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL DEFAULT 1,
    added_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (cart_id, line_item_id),
    CONSTRAINT fk_cartitems_cart FOREIGN KEY (cart_id) REFERENCES ShoppingCarts(cart_id) ON DELETE CASCADE,
    CONSTRAINT fk_cartitems_product FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Audit log table for important events (append-only)
-- ---------------------------------------------------------
CREATE TABLE AuditLogs (
    log_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    entity_type VARCHAR(50) NOT NULL,
    entity_id VARCHAR(100) NOT NULL,
    action VARCHAR(50) NOT NULL,
    payload JSON,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Indexes to improve query performance
-- ---------------------------------------------------------
CREATE INDEX idx_products_name ON Products (name(100));
CREATE INDEX idx_inventory_product ON Inventory (product_id);
CREATE INDEX idx_orders_customer ON Orders (customer_id);
CREATE INDEX idx_orderitems_product ON OrderItems (product_id);
CREATE INDEX idx_payments_order ON Payments (order_id);

-- ---------------------------------------------------------
-- Example: Views (optional) - Order summary view
-- ---------------------------------------------------------
CREATE VIEW OrderSummaries AS
SELECT
    o.order_id,
    o.placed_at,
    o.order_status,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    o.order_total,
    COALESCE(p.payment_status, 'none') AS payment_status
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
LEFT JOIN Payments p ON p.order_id = o.order_id AND p.payment_status = 'completed';

-- End of file
