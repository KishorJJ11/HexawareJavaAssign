CREATE DATABASE RetailFulfilmentDB;
USE RetailFulfilmentDB;

-- 1. Products (contains cost_price & supplier_name which will be hidden in vw_order_summary)
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    supplier_name VARCHAR(80) NOT NULL,
    cost_price DECIMAL(10,2) NOT NULL,
    selling_price DECIMAL(10,2) NOT NULL,
    stock_qty INT NOT NULL CHECK (stock_qty >= 0),
    reorder_level INT NOT NULL DEFAULT 10
) ENGINE=InnoDB;

-- 2. Orders
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(80) NOT NULL,
    order_date DATE NOT NULL,
    status ENUM('Pending', 'Shipped', 'Delivered', 'Cancelled') DEFAULT 'Pending'
) ENGINE=InnoDB;

-- 3. Order Lines
CREATE TABLE order_lines (
    line_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

-- 4. Follow-up Logs (used in Task 4 for orders pending > 3 days)
CREATE TABLE followup_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    followup_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    note VARCHAR(200) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;


INSERT INTO products (product_name, supplier_name, cost_price, selling_price, stock_qty, reorder_level) VALUES
('Wireless Mouse', 'Apex Tech Imports', 450.00, 800.00, 50, 15),
('Mechanical Keyboard', 'Global Peripherals', 2100.00, 3500.00, 6, 10),   -- Low stock
('USB-C Hub', 'Apex Tech Imports', 600.00, 1200.00, 4, 10),              -- Low stock
('Ergonomic Chair', 'Elite Home Supplies', 6000.00, 9500.00, 20, 5),
('Laptop Stand', 'Metro Wholesale Co', 500.00, 1100.00, 8, 10);          -- Low stock

-- Orders 1 & 2 are Pending for > 3 days (for Task 4 cursor demo)
INSERT INTO orders (customer_name, order_date, status) VALUES
('Kishor Kumar', CURDATE() - INTERVAL 6 DAY, 'Pending'),
('Priya Suresh', CURDATE() - INTERVAL 4 DAY, 'Pending'),
('Rohan Murali', CURDATE() - INTERVAL 1 DAY, 'Pending'),
('Ananya Singh', CURDATE() - INTERVAL 5 DAY, 'Shipped');

INSERT INTO order_lines (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 800.00),
(1, 3, 1, 1200.00),
(2, 2, 1, 3500.00),
(3, 4, 1, 9500.00),
(4, 5, 2, 1100.00);