CREATE TABLE drivers (
    driver_id INT PRIMARY KEY,
    driver_name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE riders (
    rider_id INT PRIMARY KEY,
    rider_name VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE rides (
    ride_id INT PRIMARY KEY,
    rider_id INT,
    driver_id INT,
    start_time DATETIME,
    end_time DATETIME,
    status VARCHAR(20),         -- 'Completed', 'Cancelled'
    ride_type VARCHAR(20),      -- 'Shared', 'Premium', 'Economy'
    city VARCHAR(50),
    FOREIGN KEY (rider_id) REFERENCES riders(rider_id),
    FOREIGN KEY (driver_id) REFERENCES drivers(driver_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    ride_id INT,
    amount DECIMAL(10,2),
    payment_time DATETIME,
    FOREIGN KEY (ride_id) REFERENCES rides(ride_id)
);
SELECT 
    d.driver_id,
    d.driver_name,
    ROUND(AVG(TIMESTAMPDIFF(MINUTE, r.start_time, r.end_time)), 2) AS avg_ride_duration_min
FROM drivers d
JOIN rides r ON d.driver_id = r.driver_id
WHERE r.status = 'Completed'
GROUP BY d.driver_id, d.driver_name;
SELECT 
    r1.city,
    r1.rider_id,
    r1.rider_name,
    COUNT(r2.ride_id) AS total_rides
FROM riders r1
JOIN rides r2 ON r1.rider_id = r2.rider_id
GROUP BY r1.city, r1.rider_id, r1.rider_name
HAVING COUNT(r2.ride_id) = (
    SELECT MAX(ride_count)
    FROM (
        SELECT COUNT(ride_id) AS ride_count
        FROM rides r3
        JOIN riders r4 ON r3.rider_id = r4.rider_id
        WHERE r4.city = r1.city
        GROUP BY r3.rider_id
    ) AS city_top_riders
);
SELECT 
    ride_id,
    rider_id,
    driver_id,
    ride_type,
    CASE
        WHEN ride_type = 'Shared' THEN 'Budget Ride'
        WHEN ride_type = 'Economy' THEN 'Standard Ride'
        WHEN ride_type = 'Premium' THEN 'Luxury Ride'
        ELSE 'Unknown Type'
    END AS ride_category
FROM rides;
-- Completed Rides
SELECT ride_id, rider_id, driver_id, status
FROM rides
WHERE status = 'Completed'

UNION

-- Cancelled Rides
SELECT ride_id, rider_id, driver_id, status
FROM rides
WHERE status = 'Cancelled';
SELECT 
    r.city,
    SUM(p.amount) AS total_earnings
FROM rides r
JOIN payments p ON r.ride_id = p.ride_id
WHERE r.status = 'Completed'
GROUP BY r.city;
SELECT *
FROM rides
WHERE 
    (TIME(start_time) BETWEEN '07:00:00' AND '10:00:00'
     OR TIME(start_time) BETWEEN '17:00:00' AND '20:00:00')
  AND status = 'Completed';
