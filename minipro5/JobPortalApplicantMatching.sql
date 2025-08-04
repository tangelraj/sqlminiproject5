CREATE TABLE companies (
    company_id INT PRIMARY KEY,
    company_name VARCHAR(100)
);

CREATE TABLE jobs (
    job_id INT PRIMARY KEY,
    company_id INT,
    job_title VARCHAR(100),
    job_type VARCHAR(20), -- 'Full-Time' or 'Internship'
    posted_date DATE,
    FOREIGN KEY (company_id) REFERENCES companies(company_id)
);

CREATE TABLE applicants (
    applicant_id INT PRIMARY KEY,
    applicant_name VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE applications (
    application_id INT PRIMARY KEY,
    applicant_id INT,
    job_id INT,
    status VARCHAR(20), -- 'Shortlisted', 'Rejected', 'In Review'
    applied_date DATE,
    FOREIGN KEY (applicant_id) REFERENCES applicants(applicant_id),
    FOREIGN KEY (job_id) REFERENCES jobs(job_id)
);
SELECT j.job_id, j.job_title, a.applicant_id
FROM applications a
JOIN jobs j ON a.job_id = j.job_id
WHERE a.applicant_id IN (
    SELECT applicant_id
    FROM applications
    GROUP BY applicant_id
    HAVING COUNT(*) > 3
);
SELECT 
    application_id,
    applicant_id,
    job_id,
    status,
    CASE 
        WHEN status = 'Shortlisted' THEN '✅ Shortlisted'
        WHEN status = 'Rejected' THEN '❌ Rejected'
        WHEN status = 'In Review' THEN '🕒 In Review'
        ELSE 'Unknown'
    END AS status_label
FROM applications;
SELECT 
    j.job_id,
    j.job_title,
    COUNT(a.application_id) AS total_applications
FROM jobs j
LEFT JOIN applications a ON j.job_id = a.job_id
GROUP BY j.job_id, j.job_title;
-- Full-time jobs
SELECT job_id, job_title, 'Full-Time' AS job_type
FROM jobs
WHERE job_type = 'Full-Time'

UNION

-- Internship jobs
SELECT job_id, job_title, 'Internship' AS job_type
FROM jobs
WHERE job_type = 'Internship';
SELECT 
    a1.applicant_id,
    ap.applicant_name,
    a1.job_id,
    j.job_title,
    COUNT(a1.application_id) AS applications_count
FROM applications a1
JOIN applicants ap ON a1.applicant_id = ap.applicant_id
JOIN jobs j ON a1.job_id = j.job_id
GROUP BY a1.applicant_id, a1.job_id, ap.applicant_name, j.job_title
HAVING COUNT(a1.application_id) = (
    SELECT MAX(app_count)
    FROM (
        SELECT job_id, COUNT(*) AS app_count
        FROM applications a2
        WHERE a2.applicant_id = a1.applicant_id
        GROUP BY job_id
    ) AS job_counts
);
SELECT *
FROM applications
WHERE applied_date >= CURDATE() - INTERVAL 14 DAY;
