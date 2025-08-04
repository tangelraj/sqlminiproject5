CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100)
);

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100)
);

CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    enroll_date DATE
);

CREATE TABLE completion (
    completion_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    score INT,
    completion_date DATE
);
SELECT 
    c.course_id,
    c.course_name,
    ROUND((completed.total_completed * 100.0) / enrolled.total_enrolled, 2) AS completion_rate_percent
FROM courses c
JOIN (
    SELECT course_id, COUNT(*) AS total_enrolled
    FROM enrollments
    GROUP BY course_id
) AS enrolled ON c.course_id = enrolled.course_id
JOIN (
    SELECT course_id, COUNT(*) AS total_completed
    FROM completion
    GROUP BY course_id
) AS completed ON c.course_id = completed.course_id;
SELECT student_id FROM completion c
JOIN courses co ON c.course_id = co.course_id
WHERE co.course_name = 'SQL'

INTERSECT

SELECT student_id FROM completion c
JOIN courses co ON c.course_id = co.course_id
WHERE co.course_name = 'Python';
SELECT DISTINCT student_id
FROM completion c1
JOIN courses co1 ON c1.course_id = co1.course_id
WHERE co1.course_name = 'SQL'
AND student_id IN (
    SELECT student_id
    FROM completion c2
    JOIN courses co2 ON c2.course_id = co2.course_id
    WHERE co2.course_name = 'Python'
);
SELECT student_id, course_id
FROM enrollments
WHERE course_id = 101  -- Example: SQL batch

UNION

SELECT student_id, course_id
FROM enrollments
WHERE course_id = 102; -- Example: Python batch
SELECT 
    s.student_name,
    c.course_name,
    cp.score,
    CASE
        WHEN cp.score >= 90 THEN 'A'
        WHEN cp.score >= 75 THEN 'B'
        WHEN cp.score >= 60 THEN 'C'
        ELSE 'F'
    END AS grade
FROM completion cp
JOIN students s ON cp.student_id = s.student_id
JOIN courses c ON cp.course_id = c.course_id;
SELECT 
    cp.student_id,
    s.student_name,
    c.course_name,
    cp.score
FROM completion cp
JOIN students s ON cp.student_id = s.student_id
JOIN courses c ON cp.course_id = c.course_id
WHERE cp.score = (
    SELECT MAX(score)
    FROM completion
    WHERE course_id = cp.course_id
);
SELECT 
    MONTH(completion_date) AS month,
    YEAR(completion_date) AS year,
    COUNT(*) AS completions
FROM completion
GROUP BY YEAR(completion_date), MONTH(completion_date)
ORDER BY year, month;
