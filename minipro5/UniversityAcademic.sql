CREATE TABLE students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100),
    course_id INT,
    enrollment_date DATE
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    course_level VARCHAR(50)  -- e.g., 'Undergraduate', 'Postgraduate'
);

CREATE TABLE subjects (
    subject_id INT PRIMARY KEY,
    subject_name VARCHAR(100),
    course_id INT,
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

CREATE TABLE results (
    result_id INT PRIMARY KEY,
    student_id INT,
    subject_id INT,
    exam_type VARCHAR(20),   -- 'Midterm' or 'Final'
    marks INT,
    exam_date DATE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);
SELECT 
    s.student_id,
    s.student_name,
    r.marks
FROM students s
JOIN results r ON s.student_id = r.student_id
WHERE r.marks > (
    SELECT AVG(marks)
    FROM results
    WHERE subject_id = r.subject_id
);
SELECT 
    sub.subject_id,
    sub.subject_name,
    sub.avg_marks
FROM (
    SELECT 
        su.subject_id,
        su.subject_name,
        AVG(r.marks) AS avg_marks
    FROM subjects su
    JOIN results r ON su.subject_id = r.subject_id
    GROUP BY su.subject_id, su.subject_name
) AS sub;
SELECT student_id, subject_id, marks, 'Midterm' AS exam
FROM results
WHERE exam_type = 'Midterm'

UNION ALL

SELECT student_id, subject_id, marks, 'Final' AS exam
FROM results
WHERE exam_type = 'Final';
SELECT 
    s.student_name,
    su.subject_name,
    r.marks,
    CASE
        WHEN r.marks >= 90 THEN 'A+'
        WHEN r.marks >= 75 THEN 'A'
        WHEN r.marks >= 60 THEN 'B'
        WHEN r.marks >= 50 THEN 'C'
        ELSE 'F'
    END AS grade
FROM students s
JOIN results r ON s.student_id = r.student_id
JOIN subjects su ON r.subject_id = su.subject_id;
SELECT 
    c.course_level,
    AVG(r.marks) AS avg_marks
FROM students s
JOIN courses c ON s.course_id = c.course_id
JOIN results r ON s.student_id = r.student_id
GROUP BY c.course_level;
SELECT 
    student_id,
    student_name,
    enrollment_date
FROM students
WHERE enrollment_date >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR);
