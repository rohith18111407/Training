CREATE TABLE employees (
    emp_id INT,
    emp_name VARCHAR(50),
    dept VARCHAR(20),
    salary INT,
    join_date DATE
);
 
INSERT INTO employees VALUES
(1,  'Asha',   'Sales', 60000, '2023-01-15'),
(2,  'Vikram', 'Sales', 60000, '2023-02-10'),
(3,  'Neha',   'Sales', 50000, '2023-03-05'),
(4,  'Arun',   'HR',    45000, '2023-01-20'),
(5,  'Isha',   'HR',    42000, '2023-04-11'),
(6,  'Kiran',  'HR',    50000, '2023-05-01'),
(7,  'Meena',  'IT',    70000, '2023-02-18'),
(8,  'Ravi',   'IT',    65000, '2023-03-25'),
(9,  'Tina',   'IT',    65000, '2023-04-14'),
(10, 'Raj',    'IT',    60000, '2023-05-20');

SELECT *
FROM employees;


-- ROW_NUMBER()

SELECT emp_name,dept,salary,
ROW_NUMBER() OVER (PARTITION BY dept ORDER BY salary DESC) AS row_num
FROM employees;


-- RANK()/DENSE_RANK()

--RANK() -> Leaves a gap
-- 60000 ->1
-- 60000 ->1
-- 75000 ->3

--DENSE_RANK() -> Does not leave a gap
-- 60000 ->1
-- 60000 ->1
-- 75000 ->3

SELECT emp_name,dept,salary,
ROW_NUMBER() OVER (PARTITION BY dept ORDER BY salary DESC) AS row_num
FROM employees;



-- Number employees in each department by salary (highest first).
 
SELECT
  emp_name, dept, salary,
  ROW_NUMBER() OVER (PARTITION BY dept ORDER BY salary DESC) AS row_num
FROM employees;
 
 
-- Handle ties in salaries.
 
SELECT
  emp_name, dept, salary,
  RANK()  OVER (PARTITION BY dept ORDER BY salary DESC)   AS rank_pos
FROM employees;
 
 
-- Dense_rank()
 
 
SELECT
  emp_name, dept, salary,
  DENSE_RANK() OVER (PARTITION BY dept ORDER BY salary DESC)       AS dense_rank_pos
FROM employees;
 
 
-- Within each department, accumulate salaries from highest to current.
 
SELECT
  dept,
  emp_name,
  salary,
  SUM(salary) OVER (
    PARTITION BY dept
    ORDER BY salary DESC, emp_id
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS running_total_salary_in_dept
FROM employees
ORDER BY dept, salary DESC, emp_id;
 
-- LAG()
 
SELECT
  dept,
  emp_name,
  salary,
  LAG(salary, 1) OVER (
    PARTITION BY dept
    ORDER BY salary DESC, emp_id
  ) AS prev_salary_in_dept
FROM employees
 
 
-- lead()
 
SELECT
  dept,
  emp_name,
  salary,
  LEAD(salary, 1) OVER (
    PARTITION BY dept
    ORDER BY salary DESC, emp_id
  ) AS next_salary_in_dept
FROM employees
ORDER BY dept, salary DESC, emp_id;


-- 1.How would you assign a unique row number to each employee within their department, ordered by salary from highest to lowest?

SELECT
  emp_id,
  emp_name,
  dept,
  salary,
  ROW_NUMBER() OVER (PARTITION BY dept ORDER BY salary DESC) AS row_num
FROM employees
ORDER BY dept, row_num;

-- 2. How can you rank employees within each department based on salary, leaving gaps when salaries are tied?

SELECT
  emp_name, dept, salary,
  RANK()  OVER (PARTITION BY dept ORDER BY salary DESC)   AS rank_pos
FROM employees;

-- 3. How can you rank employees within each department by salary without leaving gaps when salaries are tied?

SELECT
  emp_name, dept, salary,
  DENSE_RANK()  OVER (PARTITION BY dept ORDER BY salary DESC)   AS rank_pos
FROM employees;

-- 4. How would you calculate the cumulative total salary within each department?

SELECT
  emp_id,
  emp_name,
  dept,
  salary,
  SUM(salary) OVER (
    PARTITION BY dept 
    ORDER BY salary DESC
  ) AS cumulative_salary
FROM employees;

SELECT emp_name, dept, salary,
       SUM(salary) OVER (
         PARTITION BY dept
         ORDER BY salary DESC, emp_id 
       ) AS running_total
FROM employees
ORDER BY dept, salary DESC, emp_id;

-- 5. How can you calculate the cumulative average salary within each department?

SELECT
  emp_id,
  emp_name,
  dept,
  salary,
  AVG(salary) OVER (
    PARTITION BY dept 
    ORDER BY salary DESC, emp_id
  ) AS average_salary
FROM employees;



