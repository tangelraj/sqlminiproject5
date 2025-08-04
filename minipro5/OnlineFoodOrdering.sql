CREATE TABLE restaurants (
    restaurant_id INT PRIMARY KEY,
    name VARCHAR(100),
    area VARCHAR(100)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    area VARCHAR(100)
);

CREATE TABLE dishes (
    dish_id INT PRIMARY KEY,
    dish_name VARCHAR(100),
    restaurant_id INT,
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    dish_id INT,
    order_type VARCHAR(10), -- 'Delivery' or 'Pickup'
    order_date DATE,
    quantity INT,
    amount DECIMAL(10, 2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (dish_id) REFERENCES dishes(dish_id)
);
SELECT 
    d.dish_name,
    COUNT(o.order_id) AS dish_orders,
    ROUND(
        (COUNT(o.order_id) * 100.0) / 
        (SELECT COUNT(*) FROM orders), 2
    ) AS popularity_percent
FROM dishes d
JOIN orders o ON d.dish_id = o.dish_id
GROUP BY d.dish_name;
SELECT 
    r.area,
    COUNT(o.order_id) AS total_orders
FROM (
    SELECT o.order_id, o.customer_id, c.area
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
) AS area_orders
JOIN restaurants r ON r.area = area_orders.area
GROUP BY r.area;
SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders,
    CASE 
        WHEN COUNT(o.order_id) >= 20 THEN 'Frequent'
        WHEN COUNT(o.order_id) >= 10 THEN 'Regular'
        ELSE 'Occasional'
    END AS customer_type
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;
SELECT 
    c.customer_id,
    c.customer_name,
    c.area,
    SUM(o.amount) AS total_amount
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.area
HAVING SUM(o.amount) = (
    SELECT MAX(total_amt)
    FROM (
        SELECT SUM(o2.amount) AS total_amt
        FROM orders o2
        JOIN customers c2 ON o2.customer_id = c2.customer_id
        WHERE c2.area = c.area
        GROUP BY o2.customer_id
    ) AS max_by_area
);
SELECT 'Delivery' AS order_type, COUNT(*) AS total_orders
FROM orders
WHERE order_type = 'Delivery'

UNION ALL

SELECT 'Pickup', COUNT(*)
FROM orders
WHERE order_type = 'Pickup';
SELECT 
    DATE(order_date) AS order_day,
    COUNT(*) AS total_orders,
    SUM(amount) AS total_sales
FROM orders
GROUP BY DATE(order_date)
ORDER BY order_day;
