CREATE TABLE rooms (
    room_id INT PRIMARY KEY,
    room_number VARCHAR(10),
    room_type VARCHAR(20),  -- 'Economy', 'Deluxe', 'Suite'
    rate_per_night DECIMAL(10,2)
);

CREATE TABLE guests (
    guest_id INT PRIMARY KEY,
    guest_name VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    guest_id INT,
    room_id INT,
    check_in DATE,
    check_out DATE,
    status VARCHAR(20), -- 'Completed', 'Upcoming', 'Cancelled'
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    booking_id INT,
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);
SELECT 
    g.guest_id,
    g.guest_name,
    (SELECT SUM(p.amount)
     FROM bookings b
     JOIN payments p ON b.booking_id = p.booking_id
     WHERE b.guest_id = g.guest_id
    ) AS total_bill
FROM guests g;
SELECT 
    room_id,
    room_number,
    room_type,
    CASE 
        WHEN room_type = 'Economy' THEN '🟢 Economy'
        WHEN room_type = 'Deluxe' THEN '🔵 Deluxe'
        WHEN room_type = 'Suite' THEN '🔴 Suite'
        ELSE 'Unknown Type'
    END AS room_label
FROM rooms;
-- Completed bookings
SELECT booking_id, guest_id, room_id, check_in, check_out, status
FROM bookings
WHERE status = 'Completed'

UNION

-- Upcoming bookings
SELECT booking_id, guest_id, room_id, check_in, check_out, status
FROM bookings
WHERE status = 'Upcoming';
SELECT 
    b.room_id,
    r.room_type,
    b.guest_id,
    g.guest_name,
    COUNT(*) AS total_stays
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
JOIN rooms r ON b.room_id = r.room_id
GROUP BY b.room_id, r.room_type, b.guest_id, g.guest_name
HAVING COUNT(*) = (
    SELECT MAX(stay_count)
    FROM (
        SELECT guest_id, COUNT(*) AS stay_count
        FROM bookings b2
        JOIN rooms r2 ON b2.room_id = r2.room_id
        WHERE r2.room_type = r.room_type
        GROUP BY guest_id
    ) AS guest_stays
);
SELECT 
    r.room_type,
    SUM(p.amount) AS total_revenue
FROM bookings b
JOIN rooms r ON b.room_id = r.room_id
JOIN payments p ON b.booking_id = p.booking_id
GROUP BY r.room_type;
SELECT *
FROM bookings
WHERE check_in >= CURDATE() - INTERVAL 30 DAY
   OR check_out >= CURDATE() - INTERVAL 30 DAY;
