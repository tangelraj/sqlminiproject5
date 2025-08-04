CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100),
    region VARCHAR(50)
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    store_id INT,
    FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50)
);

CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    product_id INT,
    store_id INT,
    employee_id INT,
    sale_date DATE,
    quantity INT,
    amount DECIMAL(10,2),
    channel VARCHAR(20), -- 'Online' or 'Offline'
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);
SELECT 
    s.store_id,
    s.store_name,
    SUM(sa.amount) AS store_revenue,
    ROUND(
        (SUM(sa.amount) / 
        (SELECT SUM(amount) FROM sales)) * 100, 2
    ) AS revenue_percentage
FROM stores s
JOIN sales sa ON s.store_id = sa.store_id
GROUP BY s.store_id, s.store_name;
SELECT 
    e.employee_id,
    e.employee_name,
    st.region,
    SUM(s.amount) AS total_sales
FROM employees e
JOIN stores st ON e.store_id = st.store_id
JOIN sales s ON e.employee_id = s.employee_id
GROUP BY e.employee_id, e.employee_name, st.region
HAVING SUM(s.amount) = (
    SELECT MAX(SUM(s2.amount))
    FROM employees e2
    JOIN stores st2 ON e2.store_id = st2.store_id
    JOIN sales s2 ON e2.employee_id = s2.employee_id
    WHERE st2.region = st.region
    GROUP BY e2.employee_id
);
SELECT sale_id, store_id, amount, 'Online' AS channel_type
FROM sales
WHERE channel = 'Online'

UNION

SELECT sale_id, store_id, amount, 'Offline' AS channel_type
FROM sales
WHERE channel = 'Offline';
SELECT 
    p.product_id,
    p.product_name,
    SUM(s.quantity) AS total_units_sold,
    CASE 
        WHEN SUM(s.quantity) >= 1000 THEN 'Top Seller'
        WHEN SUM(s.quantity) >= 500 THEN 'Medium'
        ELSE 'Low'
    END AS sales_category
FROM products p
JOIN sales s ON p.product_id = s.product_id
GROUP BY p.product_id, p.product_name;
SELECT 
    YEAR(s.sale_date) AS sale_year,
    MONTH(s.sale_date) AS sale_month,
    SUM(s.amount) AS monthly_revenue
FROM sales s
GROUP BY YEAR(s.sale_date), MONTH(s.sale_date)
ORDER BY sale_year, sale_month;
SELECT 
    st.store_id,
    st.store_name,
    st.region,
    SUM(s.amount) AS total_sales,
    COUNT(DISTINCT s.sale_id) AS total_transactions
FROM stores st
JOIN sales s ON st.store_id = s.store_id
GROUP BY st.store_id, st.store_name, st.region;
