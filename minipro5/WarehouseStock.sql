CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    reorder_level INT
);

CREATE TABLE inventory (
    inventory_id INT PRIMARY KEY,
    product_id INT,
    quantity INT,
    location_type VARCHAR(10), -- 'Online' or 'Offline'
    expiry_date DATE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    product_id INT,
    supplier_id INT,
    order_date DATE,
    delivery_date DATE,
    expected_delivery DATE,
    fulfilled BOOLEAN,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);
SELECT *
FROM products
WHERE product_id IN (
    SELECT i.product_id
    FROM inventory i
    GROUP BY i.product_id
    HAVING SUM(i.quantity) < (
        SELECT p.reorder_level
        FROM products p
        WHERE p.product_id = i.product_id
    )
);
SELECT 
    p.product_id,
    p.product_name,
    COUNT(o.order_id) AS fulfilled_orders,
    CASE
        WHEN COUNT(o.order_id) >= 100 THEN 'Fast Moving'
        WHEN COUNT(o.order_id) BETWEEN 50 AND 99 THEN 'Medium Moving'
        ELSE 'Slow Moving'
    END AS movement_category
FROM products p
LEFT JOIN orders o ON p.product_id = o.product_id AND o.fulfilled = TRUE
GROUP BY p.product_id, p.product_name;
SELECT 
    s.supplier_id,
    s.supplier_name,
    AVG(DATEDIFF(o.delivery_date, o.expected_delivery)) AS avg_delay
FROM suppliers s
JOIN orders o ON s.supplier_id = o.supplier_id
WHERE o.fulfilled = TRUE
GROUP BY s.supplier_id, s.supplier_name
HAVING AVG(DATEDIFF(o.delivery_date, o.expected_delivery)) = (
    SELECT MIN(avg_delay)
    FROM (
        SELECT supplier_id, AVG(DATEDIFF(delivery_date, expected_delivery)) AS avg_delay
        FROM orders
        WHERE fulfilled = TRUE
        GROUP BY supplier_id
    ) AS delays
);
SELECT 
    s.supplier_id,
    s.supplier_name,
    COUNT(o.order_id) AS total_orders,
    SUM(CASE WHEN o.fulfilled = TRUE THEN 1 ELSE 0 END) AS fulfilled_orders,
    ROUND(
        SUM(CASE WHEN o.fulfilled = TRUE THEN 1 ELSE 0 END) * 100.0 / COUNT(o.order_id),
        2
    ) AS fulfillment_rate_pct
FROM suppliers s
JOIN orders o ON s.supplier_id = o.supplier_id
GROUP BY s.supplier_id, s.supplier_name;
SELECT 
    i.product_id,
    p.product_name,
    i.quantity,
    i.location_type
FROM inventory i
JOIN products p ON i.product_id = p.product_id
WHERE i.location_type = 'Online'

UNION ALL

SELECT 
    i.product_id,
    p.product_name,
    i.quantity,
    i.location_type
FROM inventory i
JOIN products p ON i.product_id = p.product_id
WHERE i.location_type = 'Offline';
SELECT 
    i.product_id,
    p.product_name,
    i.quantity,
    i.expiry_date
FROM inventory i
JOIN products p ON i.product_id = p.product_id
WHERE i.expiry_date <= CURDATE() + INTERVAL 7 DAY;
