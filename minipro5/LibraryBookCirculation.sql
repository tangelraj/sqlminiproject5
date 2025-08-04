CREATE TABLE books (
    book_id INT PRIMARY KEY,
    title VARCHAR(100),
    genre VARCHAR(50)
);

CREATE TABLE members (
    member_id INT PRIMARY KEY,
    member_name VARCHAR(100)
);

CREATE TABLE loans (
    loan_id INT PRIMARY KEY,
    member_id INT,
    book_id INT,
    loan_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);

CREATE TABLE returns (
    return_id INT PRIMARY KEY,
    loan_id INT,
    return_date DATE,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);
SELECT 
    b.book_id,
    b.title,
    COUNT(l.loan_id) AS times_borrowed
FROM books b
JOIN loans l ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
HAVING COUNT(l.loan_id) > (
    SELECT AVG(book_loans)
    FROM (
        SELECT COUNT(*) AS book_loans
        FROM loans
        GROUP BY book_id
    ) AS avg_loan_stats
);
SELECT 
    m.member_id,
    m.member_name,
    COUNT(l.loan_id) AS total_loans,
    CASE 
        WHEN COUNT(l.loan_id) >= 20 THEN 'Avid Reader'
        WHEN COUNT(l.loan_id) >= 10 THEN 'Regular Reader'
        ELSE 'Occasional Reader'
    END AS member_category
FROM members m
LEFT JOIN loans l ON m.member_id = l.member_id
GROUP BY m.member_id, m.member_name;
SELECT 
    b.genre,
    COUNT(l.loan_id) AS total_loans
FROM books b
JOIN loans l ON b.book_id = l.book_id
GROUP BY b.genre
ORDER BY total_loans DESC;
-- Active: With at least one loan
SELECT DISTINCT member_id, 'Active' AS status
FROM loans

UNION

-- Inactive: No loans
SELECT m.member_id, 'Inactive' AS status
FROM members m
WHERE m.member_id NOT IN (SELECT DISTINCT member_id FROM loans);
SELECT member_id
FROM loans l
JOIN books b ON l.book_id = b.book_id
WHERE b.genre = 'Fiction'

INTERSECT

SELECT member_id
FROM loans l
JOIN books b ON l.book_id = b.book_id
WHERE b.genre = 'Non-Fiction';
SELECT DISTINCT l1.member_id
FROM loans l1
JOIN books b1 ON l1.book_id = b1.book_id
WHERE b1.genre = 'Fiction'
AND l1.member_id IN (
    SELECT l2.member_id
    FROM loans l2
    JOIN books b2 ON l2.book_id = b2.book_id
    WHERE b2.genre = 'Non-Fiction'
);
SELECT *
FROM loans
WHERE loan_date >= CURDATE() - INTERVAL 90 DAY;
