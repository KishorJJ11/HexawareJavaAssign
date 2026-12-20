USE BankLoanDB;

-- 10 Credit & Loan Portfolio Questions

-- Q1. Loans overdue by more than 3 instalments
SELECT 
    l.loan_id,
    c.full_name AS borrower_name,
    l.loan_type,
    l.loan_amount,
    COUNT(r.repayment_id) AS missed_instalments
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
JOIN repayments r ON l.loan_id = r.loan_id
WHERE r.status = 'Missed'
GROUP BY l.loan_id, c.full_name, l.loan_type, l.loan_amount
HAVING COUNT(r.repayment_id) > 3;

-- Q2. Customers with loans in more than one branch
SELECT 
    c.customer_id,
    c.full_name,
    COUNT(DISTINCT l.branch_id) AS branch_count,
    SUM(l.loan_amount) AS total_exposure
FROM customers c
JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(DISTINCT l.branch_id) > 1;

-- Q3. Guarantors who are also borrowers (Self-Join on loans)
SELECT DISTINCT
    c.customer_id,
    c.full_name AS guarantor_and_borrower,
    g.loan_id AS guaranteed_loan_id,
    l2.loan_id AS own_loan_id,
    l2.loan_amount AS own_loan_amount
FROM loans l1
JOIN guarantors g ON l1.loan_id = g.loan_id
JOIN loans l2 ON g.customer_id = l2.customer_id
JOIN customers c ON g.customer_id = c.customer_id
WHERE l1.loan_id <> l2.loan_id;

-- Q4. Branches with no loans (LEFT JOIN)
SELECT 
    b.branch_id,
    b.branch_name,
    b.city
FROM branches b
LEFT JOIN loans l ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;

-- Q5. Total loan exposure and loan count per branch
SELECT 
    b.branch_name,
    b.city,
    COUNT(l.loan_id) AS total_loans,
    COALESCE(SUM(l.loan_amount), 0.00) AS total_exposure
FROM branches b
LEFT JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name, b.city
ORDER BY total_exposure DESC;

-- Q6. Active loans with borrower and guarantor details
SELECT 
    l.loan_id,
    b_cust.full_name AS borrower_name,
    l.loan_type,
    l.loan_amount,
    COALESCE(g_cust.full_name, 'No Guarantor') AS guarantor_name,
    COALESCE(g.relationship, 'N/A') AS relationship
FROM loans l
JOIN customers b_cust ON l.customer_id = b_cust.customer_id
LEFT JOIN guarantors g ON l.loan_id = g.loan_id
LEFT JOIN customers g_cust ON g.customer_id = g_cust.customer_id
WHERE l.status = 'Active';

-- Q7. Customers who are ONLY guarantors and NOT borrowers
SELECT 
    c.customer_id,
    c.full_name,
    g.loan_id AS guaranteed_loan_id
FROM guarantors g
JOIN customers c ON g.customer_id = c.customer_id
LEFT JOIN loans l ON g.customer_id = l.customer_id
WHERE l.loan_id IS NULL;

-- Q8. Total amount repaid so far vs. original loan amount per loan
SELECT 
    l.loan_id,
    c.full_name AS borrower_name,
    l.loan_amount,
    COALESCE(SUM(CASE WHEN r.status = 'Paid' THEN r.amount ELSE 0 END), 0.00) AS total_repaid,
    (l.loan_amount - COALESCE(SUM(CASE WHEN r.status = 'Paid' THEN r.amount ELSE 0 END), 0.00)) AS remaining_balance
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
LEFT JOIN repayments r ON l.loan_id = r.loan_id
GROUP BY l.loan_id, c.full_name, l.loan_amount;

-- Q9. Loans with an interest rate higher than the bank-wide average
SELECT 
    l.loan_id,
    c.full_name,
    l.loan_type,
    l.interest_rate
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
WHERE l.interest_rate > (SELECT AVG(interest_rate) FROM loans)
ORDER BY l.interest_rate DESC;

-- Q10. Top 3 largest loans with customer and branch details
SELECT 
    l.loan_id,
    c.full_name AS borrower_name,
    b.branch_name,
    l.loan_type,
    l.loan_amount
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
JOIN branches b ON l.branch_id = b.branch_id
ORDER BY l.loan_amount DESC
LIMIT 3;


-- Customers Whose Total Loan Exposure Exceeds Branch Average

-- Correlated Subquery (compares each customer's exposure against their specific branch's average loan)
SELECT 
    c.customer_id,
    c.full_name,
    b.branch_name,
    SUM(l.loan_amount) AS customer_branch_exposure
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
JOIN branches b ON l.branch_id = b.branch_id
GROUP BY c.customer_id, c.full_name, l.branch_id, b.branch_name
HAVING SUM(l.loan_amount) > (
    SELECT AVG(l2.loan_amount)
    FROM loans l2
    WHERE l2.branch_id = l.branch_id
);

-- Uncorrelated Subquery (compares each customer's total exposure against the average of all branch averages)
SELECT 
    c.customer_id,
    c.full_name,
    SUM(l.loan_amount) AS total_customer_exposure
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
HAVING SUM(l.loan_amount) > (
    SELECT AVG(branch_avg)
    FROM (
        SELECT branch_id, AVG(loan_amount) AS branch_avg
        FROM loans
        GROUP BY branch_id
    ) AS branch_averages
);


-- Customers with a Loan but NO Repayment in the Last 60 Days
-- (Using EXISTS and NOT EXISTS)
SELECT 
    c.customer_id,
    c.full_name,
    c.phone
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM loans l2
    JOIN repayments r ON l2.loan_id = r.loan_id
    WHERE l2.customer_id = c.customer_id
      AND r.status = 'Paid'
      AND r.paid_date >= CURDATE() - INTERVAL 60 DAY
);


-- Nested Subquery – Branches Whose Highest Loan > Avg of All Branch Maximums
SELECT 
    b.branch_id,
    b.branch_name,
    MAX(l.loan_amount) AS highest_loan
FROM branches b
JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
HAVING MAX(l.loan_amount) > (
    SELECT AVG(branch_max)
    FROM (
        SELECT branch_id, MAX(loan_amount) AS branch_max
        FROM loans
        GROUP BY branch_id
    ) AS max_per_branch
);