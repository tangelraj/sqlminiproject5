CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    join_date DATE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    price DECIMAL(10,2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE reviews (
    review_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    rating INT,
    review_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
SELECT 
    c.customer_id,
    c.customer_name,
    (
        SELECT AVG(oi.quantity * p.price)
        FROM orders o
        JOIN order_items oi ON o.order_id = oi.order_id
        JOIN products p ON oi.product_id = p.product_id
        WHERE o.customer_id = c.customer_id
    ) AS avg_order_value
FROM customers c;
SELECT 
    product_id,
    product_name,
    total_revenue
FROM (
    SELECT 
        p.product_id,
        p.product_name,
        SUM(oi.quantity * p.price) AS total_revenue
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.product_id, p.product_name
) AS product_revenue;
SELECT 
    o.order_id,
    o.customer_id,
    o.order_date
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.customer_id, o.order_date
HAVING SUM(oi.quantity * (
            SELECT p.price 
            FROM products p 
            WHERE p.product_id = oi.product_id
         )) > (
    SELECT AVG(inner_oi.quantity * p2.price)
    FROM orders inner_o
    JOIN order_items inner_oi ON inner_o.order_id = inner_oi.order_id
    JOIN products p2 ON inner_oi.product_id = p2.product_id
    WHERE inner_o.customer_id = o.customer_id
);
-- Old customers (joined before 2024)
SELECT customer_id, customer_name, 'Old Customer' AS category
FROM customers
WHERE join_date < '2024-01-01'

UNION

-- New customers (joined in or after 2024)
SELECT customer_id, customer_name, 'New Customer' AS category
FROM customers
WHERE join_date >= '2024-01-01';
-- PostgreSQL / SQL Server
SELECT customer_id FROM orders
INTERSECT
SELECT customer_id FROM reviews;

-- MySQL workaround:
SELECT DISTINCT o.customer_id
FROM orders o
WHERE o.customer_id IN (SELECT customer_id FROM reviews);
SELECT 
    c.customer_id,
    c.customer_name,
    SUM(oi.quantity * p.price) AS total_spent,
    CASE 
        WHEN SUM(oi.quantity * p.price) > 50000 THEN 'High Spender'
        WHEN SUM(oi.quantity * p.price) BETWEEN 20000 AND 50000 THEN 'Medium Spender'
        ELSE 'Low Spender'
    END AS spender_category
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.customer_name;
SELECT 
    o.order_id,
    o.order_date,
    c.customer_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE YEAR(o.order_date) = YEAR(CURDATE());  -- or use '2025' explicitly
