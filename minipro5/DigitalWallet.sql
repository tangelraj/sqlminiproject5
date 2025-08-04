CREATE TABLE users (
    user_id INT PRIMARY KEY,
    user_name VARCHAR(100),
    city VARCHAR(100)
);

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    user_id INT,
    platform VARCHAR(50), -- e.g., 'WalletA', 'WalletB'
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE transactions (
    txn_id INT PRIMARY KEY,
    account_id INT,
    txn_type VARCHAR(20), -- e.g., 'CREDIT', 'DEBIT', 'REFUND'
    amount DECIMAL(10, 2),
    txn_date DATE,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);
SELECT 
    u.user_id,
    u.user_name,
    (
        SELECT AVG(t.amount)
        FROM transactions t
        JOIN accounts a ON t.account_id = a.account_id
        WHERE a.user_id = u.user_id
    ) AS avg_txn_value
FROM users u;
SELECT 
    u.city,
    SUM(t.amount) AS total_transaction_amount
FROM users u
JOIN accounts a ON u.user_id = a.user_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY u.city;
SELECT 
    t.txn_id,
    t.amount,
    t.txn_date,
    CASE 
        WHEN t.txn_type = 'CREDIT' THEN 'Credit'
        WHEN t.txn_type = 'DEBIT' THEN 'Debit'
        WHEN t.txn_type = 'REFUND' THEN 'Refund'
        ELSE 'Other'
    END AS txn_category
FROM transactions t;
SELECT a.user_id, a.account_id, t.txn_id, t.amount, t.txn_date, 'WalletA' AS platform
FROM accounts a
JOIN transactions t ON a.account_id = t.account_id
WHERE a.platform = 'WalletA'

UNION

SELECT a.user_id, a.account_id, t.txn_id, t.amount, t.txn_date, 'WalletB' AS platform
FROM accounts a
JOIN transactions t ON a.account_id = t.account_id
WHERE a.platform = 'WalletB';
SELECT user_id FROM accounts WHERE platform = 'WalletA'
INTERSECT
SELECT user_id FROM accounts WHERE platform = 'WalletB';
SELECT DISTINCT user_id
FROM accounts
WHERE platform = 'WalletA'
AND user_id IN (
    SELECT user_id FROM accounts WHERE platform = 'WalletB'
);
-- This Week's Transactions
SELECT * FROM transactions
WHERE YEARWEEK(txn_date, 1) = YEARWEEK(CURDATE(), 1);

-- This Month's Transactions
SELECT * FROM transactions
WHERE YEAR(txn_date) = YEAR(CURDATE())
  AND MONTH(txn_date) = MONTH(CURDATE());
