CREATE TABLE movies (
    movie_id INT PRIMARY KEY,
    title VARCHAR(100),
    genre VARCHAR(50),
    duration INT  -- in minutes
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE theatres (
    theatre_id INT PRIMARY KEY,
    theatre_name VARCHAR(100),
    location VARCHAR(100)
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    movie_id INT,
    customer_id INT,
    theatre_id INT,
    show_time DATETIME,
    tickets INT,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (theatre_id) REFERENCES theatres(theatre_id)
);
SELECT 
    m.movie_id,
    m.title,
    SUM(b.tickets) AS total_bookings
FROM movies m
JOIN bookings b ON m.movie_id = b.movie_id
GROUP BY m.movie_id, m.title
HAVING SUM(b.tickets) > (
    SELECT AVG(total) 
    FROM (
        SELECT SUM(tickets) AS total 
        FROM bookings 
        GROUP BY movie_id
    ) AS avg_table
);
SELECT 
    b.booking_id,
    c.customer_name,
    m.title AS movie_title,
    b.show_time,
    b.tickets
FROM bookings b
JOIN customers c ON b.customer_id = c.customer_id
JOIN movies m ON b.movie_id = m.movie_id;
SELECT 
    b.booking_id,
    c.customer_name,
    m.title AS movie_title,
    b.show_time,
    CASE 
        WHEN HOUR(b.show_time) < 12 THEN 'Morning'
        WHEN HOUR(b.show_time) < 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS time_slot
FROM bookings b
JOIN customers c ON b.customer_id = c.customer_id
JOIN movies m ON b.movie_id = m.movie_id;
SELECT customer_id FROM bookings b
JOIN movies m ON b.movie_id = m.movie_id
WHERE m.title = 'Avengers'

INTERSECT

SELECT customer_id FROM bookings b
JOIN movies m ON b.movie_id = m.movie_id
WHERE m.title = 'Batman';
SELECT DISTINCT customer_id
FROM bookings b1
JOIN movies m1 ON b1.movie_id = m1.movie_id
WHERE m1.title = 'Avengers'
AND customer_id IN (
    SELECT customer_id
    FROM bookings b2
    JOIN movies m2 ON b2.movie_id = m2.movie_id
    WHERE m2.title = 'Batman'
);
-- Weekday sales
SELECT 'Weekday' AS sale_type, SUM(tickets) AS total_tickets
FROM bookings
WHERE DAYOFWEEK(show_time) BETWEEN 2 AND 6  -- Monday to Friday

UNION ALL

-- Weekend sales
SELECT 'Weekend' AS sale_type, SUM(tickets)
FROM bookings
WHERE DAYOFWEEK(show_time) IN (1, 7);  -- Sunday and Saturday
SELECT 
    b.customer_id,
    c.customer_name,
    b.theatre_id,
    t.theatre_name,
    SUM(b.tickets) AS total_tickets
FROM bookings b
JOIN customers c ON b.customer_id = c.customer_id
JOIN theatres t ON b.theatre_id = t.theatre_id
GROUP BY b.customer_id, c.customer_name, b.theatre_id, t.theatre_name
HAVING SUM(b.tickets) = (
    SELECT MAX(total_by_customer)
    FROM (
        SELECT SUM(tickets) AS total_by_customer
        FROM bookings
        WHERE theatre_id = b.theatre_id
        GROUP BY customer_id
    ) AS max_table
);
