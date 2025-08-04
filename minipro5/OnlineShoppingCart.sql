CREATE TABLE users (
    user_id INT PRIMARY KEY,
    user_name VARCHAR(100)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50)
);

CREATE TABLE carts (
    cart_id INT PRIMARY KEY,
    user_id INT,
    created_at DATE,
    is_ordered BOOLEAN,  -- TRUE if cart converted to order
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    cart_id INT,
    user_id INT,
    order_date DATE,
    FOREIGN KEY (cart_id) REFERENCES carts(cart_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE cart_items (
    cart_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (cart_id) REFERENCES carts(cart_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE order_items (
    order_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
SELECT user_id, COUNT(*) AS abandoned_count
FROM carts
WHERE is_ordered = FALSE
GROUP BY user_id
HAVING COUNT(*) > 3;
SELECT 
    cart_id,
    user_id,
    created_at,
    CASE 
        WHEN is_ordered = TRUE THEN 'Completed'
        ELSE 'Abandoned'
    END AS cart_status
FROM carts;
-- Items added to cart
SELECT 
    ci.product_id, 
    p.product_name,
    'Added to Cart' AS action_type
FROM cart_items ci
JOIN products p ON ci.product_id = p.product_id

UNION

-- Items actually purchased
SELECT 
    oi.product_id,
    p.product_name,
    'Purchased' AS action_type
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id;
SELECT 
    c.user_id,
    ci.product_id,
    p.product_name,
    COUNT(*) AS times_abandoned
FROM carts c
JOIN cart_items ci ON c.cart_id = ci.cart_id
JOIN products p ON ci.product_id = p.product_id
WHERE c.is_ordered = FALSE
GROUP BY c.user_id, ci.product_id, p.product_name
HAVING COUNT(*) = (
    SELECT MAX(abandoned_count)
    FROM (
        SELECT COUNT(*) AS abandoned_count
        FROM carts c2
        JOIN cart_items ci2 ON c2.cart_id = ci2.cart_id
        WHERE c2.user_id = c.user_id AND c2.is_ordered = FALSE
        GROUP BY ci2.product_id
    ) AS user_abandons
);
SELECT *
FROM carts
WHERE is_ordered = FALSE
  AND created_at BETWEEN CURDATE() - INTERVAL 7 DAY AND CURDATE();
SELECT 
    u.user_id,
    u.user_name,
    COUNT(c.cart_id) AS total_carts,
    SUM(CASE WHEN c.is_ordered = TRUE THEN 1 ELSE 0 END) AS completed_carts,
    ROUND(
        SUM(CASE WHEN c.is_ordered = TRUE THEN 1 ELSE 0 END) * 100.0 / COUNT(c.cart_id),
        2
    ) AS conversion_rate_pct
FROM users u
JOIN carts c ON u.user_id = c.user_id
GROUP BY u.user_id, u.user_name;
