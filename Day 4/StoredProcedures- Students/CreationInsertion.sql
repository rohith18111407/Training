-- SCHEMA -------------------------------------------------------
CREATE TABLE students (
    student_id   SERIAL PRIMARY KEY,
    full_name    TEXT NOT NULL,
    email        TEXT UNIQUE NOT NULL,
    join_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    status       TEXT NOT NULL DEFAULT 'active'  -- active | on-hold | alumni
);
 
CREATE TABLE courses (
    course_id    SERIAL PRIMARY KEY,
    course_code  TEXT UNIQUE NOT NULL,
    title        TEXT NOT NULL,
    fee          NUMERIC(10,2) NOT NULL,
    seats        INT NOT NULL
);
 
CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id    INT NOT NULL REFERENCES students(student_id),
    course_id     INT NOT NULL REFERENCES courses(course_id),
    enrolled_on   DATE NOT NULL DEFAULT CURRENT_DATE,
    grade         TEXT,                            -- A/B/C/D/F or NULL
    payment_status TEXT NOT NULL DEFAULT 'pending' -- pending | paid | partial
);
 
CREATE TABLE instructors (
    instructor_id SERIAL PRIMARY KEY,
    name          TEXT NOT NULL,
    dept          TEXT NOT NULL
);
 
CREATE TABLE course_instructors (
    course_id     INT NOT NULL REFERENCES courses(course_id),
    instructor_id INT NOT NULL REFERENCES instructors(instructor_id),
    PRIMARY KEY (course_id, instructor_id)
);
 
CREATE TABLE payments (
    payment_id  SERIAL PRIMARY KEY,
    student_id  INT NOT NULL REFERENCES students(student_id),
    course_id   INT NOT NULL REFERENCES courses(course_id),
    amount      NUMERIC(10,2) NOT NULL,
    paid_on     DATE NOT NULL DEFAULT CURRENT_DATE,
    method      TEXT NOT NULL                         -- card, upi, cash
);
 
-- Simple audit/log table used in some exercises
CREATE TABLE audit_log (
    log_id     SERIAL PRIMARY KEY,
    action     TEXT NOT NULL,
    details    TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);


-- SEED DATA ----------------------------------------------------
INSERT INTO students (full_name, email, join_date, status) VALUES
('Alice Kumar',   'alice@example.com',   '2025-01-05', 'active'),
('Bala Singh',    'bala@example.com',    '2025-01-12', 'active'),
('Cathy Ramesh',  'cathy@example.com',   '2025-02-01', 'on-hold'),
('Dev Patel',     'dev@example.com',     '2025-02-15', 'active'),
('Esha Menon',    'esha@example.com',    '2025-03-01', 'active'),
('Farah Iyer',    'farah@example.com',   '2025-03-10', 'active'),
('Gopi Krish',    'gopi@example.com',    '2025-03-20', 'alumni'),
('Hari Prasad',   'hari@example.com',    '2025-04-01', 'active');
 
INSERT INTO courses (course_code, title, fee, seats) VALUES
('SQL101',  'Intro to SQL',                 4000,  30),
('PY101',   'Python Basics',                5000,  25),
('DBT201',  'dbt Fundamentals',             6500,  20),
('DS101',   'Data Science Starter',         8000,  18),
('DV101',   'Data Viz with Tableau',        7000,  22),
('CLD101',  'Cloud for Data Engineers',     9000,  15);
 
INSERT INTO instructors (name, dept) VALUES
('Preethi Rao', 'Data'),
('Nikhil Jain', 'Engineering'),
('Anita Roy',   'Analytics');
 
INSERT INTO course_instructors (course_id, instructor_id) VALUES
(1,1), (2,2), (3,2), (4,1), (5,3), (6,2);
 
INSERT INTO enrollments (student_id, course_id, enrolled_on, grade, payment_status) VALUES
(1,1,'2025-03-05',NULL,'partial'),
(1,2,'2025-03-20',NULL,'pending'),
(2,1,'2025-03-10','B','paid'),
(3,3,'2025-03-12',NULL,'pending'),
(4,1,'2025-03-15','A','paid'),
(4,4,'2025-04-01',NULL,'pending'),
(5,2,'2025-04-02',NULL,'pending'),
(6,5,'2025-04-03',NULL,'partial'),
(7,6,'2025-04-05','C','paid'),
(8,1,'2025-04-07',NULL,'pending');
 
INSERT INTO payments (student_id, course_id, amount, paid_on, method) VALUES
(1,1,2000,'2025-03-06','upi'),
(2,1,4000,'2025-03-11','card'),
(4,1,4000,'2025-03-16','card'),
(6,5,3000,'2025-04-04','cash'),
(7,6,9000,'2025-04-06','card');


SELECT *
FROM students;


SELECT *
FROM courses;


SELECT *
FROM instructors;

SELECT *
FROM course_instructors;

SELECT *
FROM enrollments;

SELECT *
FROM payments;



