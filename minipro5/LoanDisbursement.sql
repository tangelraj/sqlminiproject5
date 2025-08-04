CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(100)
);

CREATE TABLE loan_types (
    loan_type_id INT PRIMARY KEY,
    type_name VARCHAR(50)
);

CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    customer_id INT,
    loan_type_id INT,
    principal_amount DECIMAL(12,2),
    issue_date DATE,
    due_date DATE,
    status VARCHAR(20), -- 'Active' or 'Closed'
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (loan_type_id) REFERENCES loan_types(loan_type_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    loan_id INT,
    payment_date DATE,
    amount DECIMAL(12,2),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);
SELECT 
    l.loan_id,
    c.customer_name,
    l.principal_amount,
    (
        l.principal_amount - (
            SELECT IFNULL(SUM(p.amount), 0)
            FROM payments p
            WHERE p.loan_id = l.loan_id
        )
    ) AS outstanding_balance
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id;
SELECT 
    lt.type_name,
    SUM(p.amount) AS total_repaid
FROM loan_types lt
JOIN loans l ON lt.loan_type_id = l.loan_type_id
JOIN payments p ON l.loan_id = p.loan_id
GROUP BY lt.type_name;
SELECT 
    l.loan_id,
    c.customer_name,
    l.status,
    l.due_date,
    MAX(p.payment_date) AS last_payment_date,
    CASE 
        WHEN l.status = 'Closed' THEN 'Closed'
        WHEN MAX(p.payment_date) <= l.due_date THEN 'On Track'
        ELSE 'Delayed'
    END AS loan_status
FROM loans l
JOIN customers c ON l.customer_id = c.customer_id
LEFT JOIN payments p ON l.loan_id = p.loan_id
GROUP BY l.loan_id, c.customer_name, l.status, l.due_date;
-- Active Loans
SELECT loan_id, customer_id, 'Active' AS loan_status
FROM loans
WHERE status = 'Active'

UNION ALL

-- Closed Loans
SELECT loan_id, customer_id, 'Closed' AS loan_status
FROM loans
WHERE status = 'Closed';
SELECT 
    c.customer_id,
    c.customer_name,
    p.loan_id,
    p.amount,
    p.payment_date
FROM payments p
JOIN loans l ON p.loan_id = l.loan_id
JOIN customers c ON l.customer_id = c.customer_id
WHERE p.amount > (
    SELECT AVG(p2.amount)
    FROM payments p2
    JOIN loans l2 ON p2.loan_id = l2.loan_id
    WHERE l2.customer_id = c.customer_id
);
SELECT 
    p.payment_id,
    l.loan_id,
    c.customer_name,
    l.due_date,
    p.payment_date,
    DATEDIFF(p.payment_date, l.due_date) AS delay_days
FROM payments p
JOIN loans l ON p.loan_id = l.loan_id
JOIN customers c ON l.customer_id = c.customer_id
WHERE p.payment_date > l.due_date;
