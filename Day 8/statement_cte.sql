USE BankTransferDB;

WITH MonthlyStatement AS (
    SELECT 
        t.txn_id,
        t.account_id,
        a.account_holder,
        t.txn_date,
        t.txn_type,
        t.description,
        t.amount,
        t.balance_after,
        ROW_NUMBER() OVER (
            PARTITION BY t.account_id 
            ORDER BY t.txn_date, t.txn_id
        ) AS txn_seq_no,
        LAG(t.balance_after) OVER (
            PARTITION BY t.account_id 
            ORDER BY t.txn_date, t.txn_id
        ) AS previous_balance
    FROM transactions t
    JOIN accounts a ON t.account_id = a.account_id
    WHERE DATE_FORMAT(t.txn_date, '%Y-%m') = '2026-12'
)
SELECT 
    txn_seq_no,
    account_id,
    account_holder,
    DATE_FORMAT(txn_date, '%d-%b-%Y %H:%i') AS formatted_date,
    txn_type,
    description,
    amount,
    COALESCE(previous_balance, 0.00) AS previous_balance,
    balance_after AS closing_balance
FROM MonthlyStatement
WHERE account_id = 1
ORDER BY txn_seq_no;