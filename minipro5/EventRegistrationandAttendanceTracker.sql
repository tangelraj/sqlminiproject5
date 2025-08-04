CREATE TABLE events (
    event_id INT PRIMARY KEY,
    event_name VARCHAR(100),
    event_type VARCHAR(20),       -- 'Online' or 'Offline'
    event_date DATE,
    total_capacity INT
);

CREATE TABLE attendees (
    attendee_id INT PRIMARY KEY,
    attendee_name VARCHAR(100)
);

CREATE TABLE registrations (
    registration_id INT PRIMARY KEY,
    event_id INT,
    attendee_id INT,
    attended BOOLEAN,
    FOREIGN KEY (event_id) REFERENCES events(event_id),
    FOREIGN KEY (attendee_id) REFERENCES attendees(attendee_id)
);

CREATE TABLE feedback (
    feedback_id INT PRIMARY KEY,
    event_id INT,
    attendee_id INT,
    rating INT,  -- 1 to 5 scale
    FOREIGN KEY (event_id) REFERENCES events(event_id),
    FOREIGN KEY (attendee_id) REFERENCES attendees(attendee_id)
);
SELECT 
    e.event_id,
    e.event_name,
    (
        SELECT ROUND(AVG(f.rating), 2)
        FROM feedback f
        WHERE f.event_id = e.event_id
    ) AS avg_rating
FROM events e;
SELECT 
    e.event_id,
    e.event_name,
    COUNT(r.registration_id) AS total_registered,
    SUM(CASE WHEN r.attended THEN 1 ELSE 0 END) AS attended_count,
    ROUND((SUM(CASE WHEN r.attended THEN 1 ELSE 0 END) * 100.0) / e.total_capacity, 2) AS turnout_pct,
    CASE 
        WHEN (SUM(CASE WHEN r.attended THEN 1 ELSE 0 END) * 100.0) / e.total_capacity >= 80 THEN 'High Turnout'
        WHEN (SUM(CASE WHEN r.attended THEN 1 ELSE 0 END) * 100.0) / e.total_capacity >= 50 THEN 'Moderate Turnout'
        ELSE 'Low Turnout'
    END AS turnout_category
FROM events e
LEFT JOIN registrations r ON e.event_id = r.event_id
GROUP BY e.event_id, e.event_name, e.total_capacity;
SELECT event_id, event_name, event_type
FROM events
WHERE event_type = 'Online'

UNION ALL

SELECT event_id, event_name, event_type
FROM events
WHERE event_type = 'Offline';
SELECT 
    f.event_id,
    e.event_name,
    f.attendee_id,
    a.attendee_name,
    f.rating
FROM feedback f
JOIN attendees a ON f.attendee_id = a.attendee_id
JOIN events e ON f.event_id = e.event_id
WHERE f.rating = (
    SELECT MAX(f2.rating)
    FROM feedback f2
    WHERE f2.event_id = f.event_id
);
SELECT 
    e.event_id,
    e.event_name,
    COUNT(r.registration_id) AS registered,
    SUM(CASE WHEN r.attended THEN 1 ELSE 0 END) AS attended,
    ROUND((SUM(CASE WHEN r.attended THEN 1 ELSE 0 END) * 100.0) / COUNT(r.registration_id), 2) AS engagement_rate
FROM events e
JOIN registrations r ON e.event_id = r.event_id
GROUP BY e.event_id, e.event_name;
SELECT *
FROM events
WHERE event_date >= CURDATE()
ORDER BY event_date ASC;
