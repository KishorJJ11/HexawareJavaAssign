CREATE DATABASE BankTransferDB;
USE BankTransferDB;

CREATE TABLE accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    account_holder VARCHAR(80) NOT NULL,
    balance DECIMAL(12,2) NOT NULL CHECK (balance >= 0),
    status ENUM('Active', 'Frozen', 'Closed') DEFAULT 'Active'
) ENGINE=InnoDB;

CREATE TABLE transactions (
    txn_id INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT NOT NULL,
    txn_type ENUM('Credit', 'Debit', 'Fee') NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    balance_after DECIMAL(12,2) NOT NULL,
    txn_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    description VARCHAR(100),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
) ENGINE=InnoDB;

-- Seed Accounts (Account 3 is Frozen to test status validation)
INSERT INTO accounts (account_holder, balance, status) VALUES
('Kishor Kumar', 50000.00, 'Active'),
('Priya Suresh', 25000.00, 'Active'),
('Rohan Murali', 15000.00, 'Frozen'),
('Ananya Singh', 40000.00, 'Active');

-- Seed some initial monthly transactions for Account 1 (needed for Task 4 CTE statement)
INSERT INTO transactions (account_id, txn_type, amount, balance_after, txn_date, description) VALUES
(1, 'Credit', 20000.00, 45000.00, '2026-12-01 09:30:00', 'Salary Credit'),
(1, 'Debit',   5000.00, 40000.00, '2026-12-05 14:15:00', 'Rent Transfer'),
(1, 'Credit', 12000.00, 52000.00, '2026-12-10 11:00:00', 'Freelance Payment'),
(1, 'Debit',   2000.00, 50000.00, '2026-12-15 18:45:00', 'Electricity Bill');





USE BankTransferDB;

-- Funds Transfer with Validation (START TRANSACTION / COMMIT / ROLLBACK)
DELIMITER //

DROP PROCEDURE IF EXISTS sp_transfer_funds //

CREATE PROCEDURE sp_transfer_funds(
    IN p_from_acc INT,
    IN p_to_acc INT,
    IN p_amount DECIMAL(12,2)
)
BEGIN
    DECLARE v_from_balance DECIMAL(12,2);
    DECLARE v_from_status VARCHAR(20);
    DECLARE v_to_status VARCHAR(20);
    DECLARE v_to_balance DECIMAL(12,2);

    START TRANSACTION;

    -- Lock rows to prevent race conditions
    SELECT balance, status INTO v_from_balance, v_from_status
    FROM accounts WHERE account_id = p_from_acc FOR UPDATE;

    SELECT balance, status INTO v_to_balance, v_to_status
    FROM accounts WHERE account_id = p_to_acc FOR UPDATE;

    -- Validate account statuses and sufficient balance
    IF v_from_status <> 'Active' OR v_to_status <> 'Active' THEN
        ROLLBACK;
        SELECT 'Transfer Failed: One or both accounts are not Active' AS Result;
    ELSEIF v_from_balance < p_amount OR p_amount <= 0 THEN
        ROLLBACK;
        SELECT 'Transfer Failed: Insufficient balance or invalid amount' AS Result;
    ELSE
        -- Debit sender
        UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_from_acc;
        -- Credit receiver
        UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_to_acc;

        -- Log both transactions
        INSERT INTO transactions (account_id, txn_type, amount, balance_after, description)
        VALUES (p_from_acc, 'Debit', p_amount, v_from_balance - p_amount, CONCAT('Transfer to Acc #', p_to_acc));

        INSERT INTO transactions (account_id, txn_type, amount, balance_after, description)
        VALUES (p_to_acc, 'Credit', p_amount, v_to_balance + p_amount, CONCAT('Transfer from Acc #', p_from_acc));

        COMMIT;
        SELECT 'Transfer Successful' AS Result;
    END IF;
END //

DELIMITER ;

-- Test 1A: Valid Transfer (Account 1 -> Account 2, Rs. 5000)
CALL sp_transfer_funds(1, 2, 5000.00);
SELECT * FROM accounts WHERE account_id IN (1, 2);

-- Test 1B: Invalid Transfer to Frozen Account (Account 1 -> Account 3) -> Rolls back
CALL sp_transfer_funds(1, 3, 1000.00);


-- Deliberate Failure After Debit + ROLLBACK Evidence
-- BEFORE transaction (Check balances)
SELECT account_id, account_holder, balance FROM accounts WHERE account_id IN (1, 2);

START TRANSACTION;

-- Step A: Debit Rs. 10,000 from Account 1 (succeeds temporarily inside txn)
UPDATE accounts SET balance = balance - 10000.00 WHERE account_id = 1;

-- Step B: Deliberate Failure (e.g., trying to log transaction for non-existent account 999 -> FK Error 1452)
-- Run this line to see Error 1452, then run ROLLBACK immediately:
INSERT INTO transactions (account_id, txn_type, amount, balance_after, description)
VALUES (999, 'Credit', 10000.00, 10000.00, 'Deliberate failure test');

-- Step C: Rollback the entire transaction
ROLLBACK;

-- AFTER ROLLBACK (Balances are completely unchanged!)
SELECT account_id, account_holder, balance FROM accounts WHERE account_id IN (1, 2);


-- SAVEPOINT & ROLLBACK TO SAVEPOINT (Undo Fee Only, Retain Transfer)
-- BEFORE
SELECT account_id, account_holder, balance FROM accounts WHERE account_id IN (1, 2);

START TRANSACTION;

-- 1. Main Transfer: Account 1 -> Account 2 (Rs. 2,000)
UPDATE accounts SET balance = balance - 2000.00 WHERE account_id = 1;
UPDATE accounts SET balance = balance + 2000.00 WHERE account_id = 2;

INSERT INTO transactions (account_id, txn_type, amount, balance_after, description)
SELECT 1, 'Debit', 2000.00, balance, 'Transfer to Acc #2' FROM accounts WHERE account_id = 1;

INSERT INTO transactions (account_id, txn_type, amount, balance_after, description)
SELECT 2, 'Credit', 2000.00, balance, 'Transfer from Acc #1' FROM accounts WHERE account_id = 2;

-- 2. Create SAVEPOINT after main transfer
SAVEPOINT after_transfer;

-- 3. Fee-posting step (Rs. 50 service fee on Account 1)
UPDATE accounts SET balance = balance - 50.00 WHERE account_id = 1;
INSERT INTO transactions (account_id, txn_type, amount, balance_after, description)
SELECT 1, 'Fee', 50.00, balance, 'Transfer Service Fee' FROM accounts WHERE account_id = 1;

-- 4. Undo ONLY the fee-posting step (waive fee)
ROLLBACK TO SAVEPOINT after_transfer;

-- 5. Commit the retained transfer
COMMIT;

-- AFTER COMMIT (Rs. 2000 transfer retained, Rs. 50 fee undone!)
SELECT account_id, account_holder, balance FROM accounts WHERE account_id IN (1, 2);