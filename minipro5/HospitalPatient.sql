CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    department VARCHAR(50),
    admission_date DATE,
    discharge_date DATE
);

CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY,
    doctor_name VARCHAR(100),
    specialization VARCHAR(100)
);

CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    appointment_date DATE,
    type VARCHAR(20), -- 'Inpatient' or 'Outpatient'
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

CREATE TABLE treatments (
    treatment_id INT PRIMARY KEY,
    patient_id INT,
    treatment_type VARCHAR(100),
    bill_amount DECIMAL(10,2),
    treatment_date DATE,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);
SELECT 
    d.doctor_id,
    d.doctor_name,
    patient_count.total_patients
FROM doctors d
JOIN (
    SELECT doctor_id, COUNT(DISTINCT patient_id) AS total_patients
    FROM appointments
    GROUP BY doctor_id
) AS patient_count ON d.doctor_id = patient_count.doctor_id;
SELECT 
    p.patient_id,
    p.patient_name
FROM patients p
WHERE p.patient_id IN (
    SELECT patient_id
    FROM treatments
    GROUP BY patient_id
    HAVING COUNT(*) > 3
);
SELECT 
    p.patient_id,
    p.patient_name,
    COUNT(t.treatment_id) AS treatment_count,
    SUM(t.bill_amount) AS total_bill,
    CASE 
        WHEN COUNT(t.treatment_id) > 5 OR SUM(t.bill_amount) > 50000 THEN 'Critical'
        ELSE 'Stable'
    END AS status
FROM patients p
JOIN treatments t ON p.patient_id = t.patient_id
GROUP BY p.patient_id, p.patient_name;
SELECT 
    p1.patient_id,
    p1.patient_name,
    p1.department,
    DATEDIFF(p1.discharge_date, p1.admission_date) AS stay_duration
FROM patients p1
WHERE DATEDIFF(p1.discharge_date, p1.admission_date) = (
    SELECT MAX(DATEDIFF(p2.discharge_date, p2.admission_date))
    FROM patients p2
    WHERE p2.department = p1.department
);
SELECT DISTINCT 
    p.patient_id,
    p.patient_name,
    t.treatment_date
FROM patients p
JOIN treatments t ON p.patient_id = t.patient_id
WHERE t.treatment_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY);
SELECT 
    a.patient_id,
    a.appointment_date,
    'Inpatient' AS visit_type
FROM appointments a
WHERE a.type = 'Inpatient'

UNION

SELECT 
    a.patient_id,
    a.appointment_date,
    'Outpatient' AS visit_type
FROM appointments a
WHERE a.type = 'Outpatient';
