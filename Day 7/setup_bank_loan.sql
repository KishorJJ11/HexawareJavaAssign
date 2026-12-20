CREATE DATABASE BankLoanDB;
USE BankLoanDB;

-- 1. Branches
CREATE TABLE branches (
    branch_id INT PRIMARY KEY AUTO_INCREMENT,
    branch_name VARCHAR(60) NOT NULL,
    city VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

-- 2. Customers
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(80) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    city VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

-- 3. Loans
CREATE TABLE loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    loan_type VARCHAR(30) NOT NULL,
    loan_amount DECIMAL(12,2) NOT NULL,
    interest_rate DECIMAL(5,2) NOT NULL,
    start_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'Active',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
) ENGINE=InnoDB;

-- 4. Repayments
CREATE TABLE repayments (
    repayment_id INT PRIMARY KEY AUTO_INCREMENT,
    loan_id INT NOT NULL,
    due_date DATE NOT NULL,
    paid_date DATE,
    amount DECIMAL(10,2) NOT NULL,
    status ENUM('Paid', 'Missed') NOT NULL,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
) ENGINE=InnoDB;

-- 5. Guarantors (links a loan to a customer acting as guarantor)
CREATE TABLE guarantors (
    guarantor_id INT PRIMARY KEY AUTO_INCREMENT,
    loan_id INT NOT NULL,
    customer_id INT NOT NULL,
    relationship VARCHAR(30),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;


-- Branch 5 (Trichy) has NO loans
INSERT INTO branches (branch_name, city) VALUES
('Chennai Main', 'Chennai'),
('Anna Nagar', 'Chennai'),
('Coimbatore Central', 'Coimbatore'),
('Madurai South', 'Madurai'),
('Trichy Fort', 'Trichy');

INSERT INTO customers (full_name, phone, city) VALUES
('Kishor Kumar', '9840111222', 'Chennai'),
('Priya Suresh', '9840222333', 'Chennai'),
('Rohan Murali', '9840333444', 'Coimbatore'),
('Ananya Singh', '9840444555', 'Madurai'),
('Vikram Raj', '9840555666', 'Chennai'),
('Meera Reddy', '9840666777', 'Coimbatore'),
('Arjun Nair', '9840777888', 'Madurai');

-- Customer 1 has loans in 2 branches (Branch 1 & Branch 2)
INSERT INTO loans (customer_id, branch_id, loan_type, loan_amount, interest_rate, start_date, status) VALUES
(1, 1, 'Home', 800000.00, 8.50, '2025-06-01', 'Active'),
(1, 2, 'Vehicle', 450000.00, 9.20, '2025-09-15', 'Active'),
(2, 1, 'Personal', 200000.00, 11.50, '2026-01-10', 'Active'),
(3, 3, 'Home', 950000.00, 8.40, '2025-05-01', 'Active'),
(4, 4, 'Education', 300000.00, 7.50, '2025-08-20', 'Active'),
(5, 2, 'Personal', 150000.00, 12.00, '2026-02-01', 'Active'),
(6, 3, 'Vehicle', 350000.00, 9.50, '2025-11-01', 'Closed');

-- Repayments
INSERT INTO repayments (loan_id, due_date, paid_date, amount, status) VALUES
(1, '2026-11-01', '2026-11-01', 15000.00, 'Paid'),
(1, '2026-12-01', '2026-12-02', 15000.00, 'Paid'),
(2, '2026-12-05', '2026-12-05', 10000.00, 'Paid'),
(3, '2026-08-10', NULL, 6000.00, 'Missed'),
(3, '2026-09-10', NULL, 6000.00, 'Missed'),
(3, '2026-10-10', NULL, 6000.00, 'Missed'),
(3, '2026-11-10', NULL, 6000.00, 'Missed'),
(4, '2026-12-01', '2026-12-01', 18000.00, 'Paid'),
(5, '2026-09-15', '2026-09-15', 7500.00, 'Paid'),
(6, '2026-11-25', '2026-11-25', 5500.00, 'Paid'),
(7, '2026-10-01', '2026-10-01', 12000.00, 'Paid');

-- Guarantors
INSERT INTO guarantors (loan_id, customer_id, relationship) VALUES
(1, 2, 'Colleague'),
(2, 5, 'Friend'),
(4, 7, 'Brother'),
(5, 1, 'Cousin');