CREATE DATABASE RetailSalesDB;
USE RetailSalesDB;

-- 1. Customers
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    phone VARCHAR(20)
) ENGINE=InnoDB;

-- 2. Products
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB;

-- 3. Orders (discount has NULLs for Task 3 NULL demo)
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    delivery_date DATE,
    discount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;

-- 4. Order Items
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

-- 5. Payments
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;

-- ============================================================
-- SEED DATA
-- ============================================================

INSERT INTO customers (first_name, last_name, city, phone) VALUES
('Kishor', 'Kumar', 'Chennai', '9840111222'),
('Priya', 'Suresh', 'Coimbatore', '9840222333'),
('Rohan', 'Murali', 'Chennai', '9840333444'),
('Ananya', 'Singh', 'Madurai', NULL),
('Vikram', 'Raj', 'Coimbatore', '9840555666'),
('Meera', 'Reddy', 'Trichy', '9840666777'); -- Customer 6 has NO orders

INSERT INTO products (product_name, category, unit_price) VALUES
('Wireless Mouse', 'Electronics', 800.00),
('Mechanical Keyboard', 'Electronics', 3500.00),
('Bluetooth Speaker', 'Electronics', 2200.00),
('Ergonomic Chair', 'Furniture', 9500.00),
('Study Desk', 'Furniture', 6500.00),
('Cotton Polo T-Shirt', 'Clothing', 750.00),
('Running Shoes', 'Footwear', 2800.00);

-- Customer 1 has 4 orders (>3 for HAVING), Orders span Jan–Mar 2026
INSERT INTO orders (customer_id, order_date, delivery_date, discount) VALUES
(1, '2026-01-10', '2026-01-13', 100.00),
(1, '2026-01-22', '2026-01-25', NULL),
(2, '2026-01-22', '2026-01-26', 250.00),
(3, '2026-02-05', '2026-02-09', NULL),
(1, '2026-02-14', '2026-02-17', 150.00),
(4, '2026-02-20', '2026-02-24', NULL),
(1, '2026-03-03', '2026-03-06', 200.00),
(5, '2026-03-10', '2026-03-14', NULL);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 800.00),   -- 1600
(1, 6, 2, 750.00),   -- 1500
(2, 4, 1, 9500.00),  -- 9500
(3, 5, 1, 6500.00),  -- 6500
(3, 2, 1, 3500.00),  -- 3500
(4, 3, 2, 2200.00),  -- 4400
(5, 7, 1, 2800.00),  -- 2800
(6, 2, 2, 3500.00),  -- 7000
(7, 4, 1, 9500.00),  -- 9500
(8, 1, 3, 800.00),   -- 2400
(8, 6, 1, 750.00);   -- 750

-- Orders 7 and 8 have NO payments (for LEFT JOIN unpaid orders query)
INSERT INTO payments (order_id, payment_date, amount, payment_method) VALUES
(1, '2026-01-10', 3000.00, 'UPI'),
(2, '2026-01-22', 9500.00, 'Card'),
(3, '2026-01-22', 9750.00, 'UPI'),
(4, '2026-02-05', 4400.00, 'NetBanking'),
(5, '2026-02-14', 2650.00, 'UPI'),
(6, '2026-02-20', 7000.00, 'Card');