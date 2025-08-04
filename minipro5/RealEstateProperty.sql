CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    agent_name VARCHAR(100),
    city VARCHAR(100)
);

CREATE TABLE clients (
    client_id INT PRIMARY KEY,
    client_name VARCHAR(100)
);

CREATE TABLE properties (
    property_id INT PRIMARY KEY,
    agent_id INT,
    client_id INT,
    listing_date DATE,
    property_type VARCHAR(50),  -- e.g., 'House', 'Office', 'Land'
    status VARCHAR(20),         -- 'Listed' or 'Sold'
    city VARCHAR(100),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id),
    FOREIGN KEY (client_id) REFERENCES clients(client_id)
);

CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    property_id INT,
    sale_price DECIMAL(12, 2),
    sale_date DATE,
    FOREIGN KEY (property_id) REFERENCES properties(property_id)
);
SELECT 
    a.agent_id,
    a.agent_name,
    SUM(s.sale_price) AS total_sales
FROM agents a
JOIN properties p ON a.agent_id = p.agent_id
JOIN sales s ON p.property_id = s.property_id
GROUP BY a.agent_id, a.agent_name
HAVING SUM(s.sale_price) > (
    SELECT AVG(total_agent_sales)
    FROM (
        SELECT SUM(s2.sale_price) AS total_agent_sales
        FROM properties p2
        JOIN sales s2 ON p2.property_id = s2.property_id
        GROUP BY p2.agent_id
    ) AS avg_table
);
SELECT 
    property_id,
    property_type,
    CASE
        WHEN property_type IN ('House', 'Apartment', 'Villa') THEN 'Residential'
        WHEN property_type IN ('Office', 'Shop', 'Warehouse') THEN 'Commercial'
        ELSE 'Other'
    END AS category
FROM properties;
-- Sold Properties
SELECT property_id, 'Sold' AS status
FROM properties
WHERE status = 'Sold'

UNION ALL

-- Still Listed Properties
SELECT property_id, 'Listed' AS status
FROM properties
WHERE status = 'Listed';
SELECT 
    a.agent_id,
    a.agent_name,
    p.property_id,
    s.sale_price
FROM agents a
JOIN properties p ON a.agent_id = p.agent_id
JOIN sales s ON p.property_id = s.property_id
WHERE s.sale_price = (
    SELECT MAX(s2.sale_price)
    FROM properties p2
    JOIN sales s2 ON p2.property_id = s2.property_id
    WHERE p2.agent_id = a.agent_id
);
SELECT 
    a.agent_id,
    a.agent_name,
    p.city,
    SUM(s.sale_price) AS total_sales
FROM agents a
JOIN properties p ON a.agent_id = p.agent_id
JOIN sales s ON p.property_id = s.property_id
GROUP BY a.agent_id, a.agent_name, p.city;
SELECT 
    p.property_id,
    p.listing_date,
    s.sale_date,
    DATEDIFF(s.sale_date, p.listing_date) AS days_on_market
FROM properties p
JOIN sales s ON p.property_id = s.property_id;
