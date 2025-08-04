CREATE TABLE clients (
    client_id INT PRIMARY KEY,
    client_name VARCHAR(100)
);

CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    agent_name VARCHAR(100)
);

CREATE TABLE claims (
    claim_id INT PRIMARY KEY,
    client_id INT,
    agent_id INT,
    insurance_type VARCHAR(50), -- e.g., 'Health', 'Auto', 'Life'
    claim_amount DECIMAL(10,2),
    claim_status VARCHAR(20),   -- 'Approved', 'Pending', 'Rejected'
    claim_date DATE,
    policy_type VARCHAR(20),    -- 'Old' or 'New'
    FOREIGN KEY (client_id) REFERENCES clients(client_id),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    claim_id INT,
    amount_paid DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (claim_id) REFERENCES claims(claim_id)
);
SELECT 
    insurance_type,
    ROUND(AVG(claim_amount), 2) AS avg_claim_amount
FROM
    claims
GROUP BY insurance_type;
SELECT 
    claim_id,
    client_id,
    claim_amount,
    claim_status,
    CASE 
        WHEN claim_status = 'Approved' THEN '✅ Approved'
        WHEN claim_status = 'Pending' THEN '⏳ Pending'
        WHEN claim_status = 'Rejected' THEN '❌ Rejected'
        ELSE 'Unknown'
    END AS status_label
FROM claims;
-- Old Policy Claims
SELECT claim_id, client_id, claim_amount, 'Old' AS policy_group
FROM claims
WHERE policy_type = 'Old'

UNION ALL

-- New Policy Claims
SELECT claim_id, client_id, claim_amount, 'New' AS policy_group
FROM claims
WHERE policy_type = 'New';
SELECT 
    c.claim_id,
    c.client_id,
    cl.client_name,
    c.claim_amount
FROM claims c
JOIN clients cl ON c.client_id = cl.client_id
WHERE c.claim_amount = (
    SELECT MAX(c2.claim_amount)
    FROM claims c2
    WHERE c2.client_id = c.client_id
);
SELECT 
    a.agent_id,
    a.agent_name,
    COUNT(c.claim_id) AS total_claims,
    ROUND(AVG(c.claim_amount), 2) AS avg_claim_amount
FROM agents a
LEFT JOIN claims c ON a.agent_id = c.agent_id
GROUP BY a.agent_id, a.agent_name;
SELECT *
FROM claims
WHERE QUARTER(claim_date) = QUARTER(CURDATE())
  AND YEAR(claim_date) = YEAR(CURDATE());