CREATE TABLE users (
    user_id INT PRIMARY KEY,
    user_name VARCHAR(100),
    signup_date DATE,
    activity_status VARCHAR(20)  -- 'Active', 'Inactive', 'Trial'
);

CREATE TABLE plans (
    plan_id INT PRIMARY KEY,
    plan_name VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY,
    user_id INT,
    plan_id INT,
    start_date DATE,
    end_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    user_id INT,
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
SELECT 
    p.plan_id,
    p.plan_name,
    AVG(plan_rev.total_amount) AS avg_revenue
FROM plans p
JOIN (
    SELECT s.plan_id, SUM(pay.amount) AS total_amount
    FROM subscriptions s
    JOIN payments pay ON s.user_id = pay.user_id
    GROUP BY s.plan_id
) AS plan_rev ON p.plan_id = plan_rev.plan_id
GROUP BY p.plan_id, p.plan_name;
SELECT 
    user_id,
    user_name,
    CASE 
        WHEN activity_status = 'Active' THEN 'Active'
        WHEN activity_status = 'Trial' THEN 'Trial User'
        ELSE 'Inactive'
    END AS user_status
FROM users;
-- Paid users
SELECT u.user_id, u.user_name, 'Paid' AS tier
FROM users u
JOIN subscriptions s ON u.user_id = s.user_id
JOIN plans p ON s.plan_id = p.plan_id
WHERE p.price > 0

UNION

-- Free-tier users
SELECT u.user_id, u.user_name, 'Free' AS tier
FROM users u
JOIN subscriptions s ON u.user_id = s.user_id
JOIN plans p ON s.plan_id = p.plan_id
WHERE p.price = 0;
SELECT 
    YEAR(payment_date) AS year,
    MONTH(payment_date) AS month,
    SUM(amount) AS total_revenue
FROM payments
GROUP BY YEAR(payment_date), MONTH(payment_date)
ORDER BY year, month;
SELECT 
    u.user_id,
    u.user_name,
    DATEDIFF(s.end_date, s.start_date) AS subscription_duration
FROM users u
JOIN subscriptions s ON u.user_id = s.user_id
WHERE DATEDIFF(s.end_date, s.start_date) = (
    SELECT MAX(DATEDIFF(s2.end_date, s2.start_date))
    FROM subscriptions s2
    WHERE s2.user_id = u.user_id
);
SELECT 
    s.subscription_id,
    u.user_name,
    s.end_date
FROM subscriptions s
JOIN users u ON s.user_id = u.user_id
WHERE s.end_date BETWEEN CURDATE() AND CURDATE() + INTERVAL 7 DAY;
