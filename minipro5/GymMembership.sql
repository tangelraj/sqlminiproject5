CREATE TABLE members (
    member_id INT PRIMARY KEY,
    member_name VARCHAR(100),
    join_date DATE,
    membership_expiry DATE,
    goal_completion_percent INT
);

CREATE TABLE trainers (
    trainer_id INT PRIMARY KEY,
    trainer_name VARCHAR(100)
);

CREATE TABLE sessions (
    session_id INT PRIMARY KEY,
    member_id INT,
    trainer_id INT,
    session_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    member_id INT,
    amount DECIMAL(10, 2),
    payment_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);
SELECT 
    m.member_id,
    m.member_name,
    (
        SELECT COUNT(*) 
        FROM sessions s 
        WHERE s.member_id = m.member_id
    ) AS total_sessions,
    (
        SELECT ROUND(AVG(session_count), 2)
        FROM (
            SELECT COUNT(*) AS session_count
            FROM sessions
            GROUP BY member_id
        ) AS avg_table
    ) AS average_sessions
FROM members m;
SELECT 
    member_id,
    member_name,
    goal_completion_percent,
    CASE
        WHEN goal_completion_percent >= 90 THEN 'Achiever'
        WHEN goal_completion_percent >= 60 THEN 'On Track'
        ELSE 'Needs Improvement'
    END AS goal_status
FROM members;
SELECT 
    s.member_id,
    m.member_name,
    s.trainer_id,
    t.trainer_name,
    COUNT(*) AS session_count
FROM sessions s
JOIN members m ON s.member_id = m.member_id
JOIN trainers t ON s.trainer_id = t.trainer_id
GROUP BY s.trainer_id, s.member_id, m.member_name, t.trainer_name
HAVING COUNT(*) = (
    SELECT MAX(session_count)
    FROM (
        SELECT COUNT(*) AS session_count
        FROM sessions s2
        WHERE s2.trainer_id = s.trainer_id
        GROUP BY s2.member_id
    ) AS max_table
);
SELECT 
    t.trainer_id,
    t.trainer_name,
    COUNT(s.session_id) AS total_sessions
FROM trainers t
LEFT JOIN sessions s ON t.trainer_id = s.trainer_id
GROUP BY t.trainer_id, t.trainer_name;
-- Active memberships
SELECT member_id, member_name, 'Active' AS status
FROM members
WHERE membership_expiry >= CURDATE()

UNION ALL

-- Expired memberships
SELECT member_id, member_name, 'Expired' AS status
FROM members
WHERE membership_expiry < CURDATE();
SELECT *
FROM members
WHERE MONTH(membership_expiry) = MONTH(CURDATE())
  AND YEAR(membership_expiry) = YEAR(CURDATE());
