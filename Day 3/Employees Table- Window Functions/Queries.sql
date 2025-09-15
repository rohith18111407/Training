-- 1. How can you find the salary of the previous employee within the same department, 
-- ordered by salary?

SELECT *
FROM employees;

SELECT emp_id,emp_name,dept,salary,
	LAG(salary) OVER (PARTITION BY dept ORDER BY salary DESC,emp_id) AS prev_salary_in_dept
FROM employees;


-- 2.How can you calculate the difference between an employee’s salary and 
-- the previous employee’s salary in the same department?

SELECT emp_id,emp_name,dept,salary,
	salary-LAG(salary) OVER (
		PARTITION BY dept 
		ORDER BY salary DESC,emp_id
	) AS salary_difference
FROM employees;


-- 3.How can you find the salary of the next employee within the same department, ordered by salary?

SELECT emp_id,emp_name,dept,salary,
	LEAD(salary) OVER (PARTITION BY dept ORDER BY salary DESC,emp_id) AS next_salary_in_dept
FROM employees;



-- 4. How would you display the highest salary in each department alongside every employee row?

SELECT emp_id,emp_name,dept,salary,
	MAX(salary) OVER (
		PARTITION BY dept
	) AS max_salary_in_dept
FROM employees;

-- 5. How can you display the lowest salary in each department alongside every employee row?

SELECT emp_id,emp_name,dept,salary,
	MIN(salary) OVER (
		PARTITION BY dept
	) AS MIN_salary_in_dept
FROM employees;


-- 6. How would you calculate the average salary in each department and show it in every employee row?

SELECT emp_id,emp_name,dept,salary,
	AVG(salary) OVER (
		PARTITION BY dept
	) AS avg_salary_in_dept
FROM employees;


-- 7.How can you show the total salary in each department alongside every employee row?

SELECT emp_id,emp_name,dept,salary,
	SUM(salary) OVER (
		PARTITION BY dept
	) AS total_salary_in_dept
FROM employees;


-- 8.How would you calculate each employee’s salary as a percentage of their department’s total salary?

SELECT
  emp_id,
  emp_name,
  dept,
  salary,
  ROUND(
    salary * 100.0 / SUM(salary) OVER (PARTITION BY dept),
    2
  ) AS salary_percentage_in_dept
FROM employees;


-- 9.How can you calculate each employee’s salary as a difference from their department’s average salary?

SELECT emp_id,emp_name,dept,salary,
	ROUND(salary-AVG(salary) OVER (
		PARTITION BY dept
	),2) AS salary_diff_from_avg_in_dept
FROM employees;

--10. How would you calculate the running total of salaries across the entire company (not by dept)?

SELECT emp_id, emp_name, dept, salary,
	SUM(salary) OVER (ORDER BY emp_id) AS running_tot_salaries
FROM employees;


-- 11. How can you assign a row number to employees across the entire company, ordered by salary?

SELECT emp_id, emp_name,DEPT, salary,
	ROW_NUMBER() OVER(
		ORDER BY emp_id
	) AS row_number_entire_company
FROM employees;

-- 12. How would you find the top 3 employees in each department based on salary using window functions?

WITH ranked_employees AS (
	SELECT emp_id, emp_name, dept, salary,
		ROW_NUMBER() OVER(
			PARTITION BY dept ORDER BY salary DESC
		) AS row_number_dept
	FROM employees
)
SELECT *
FROM ranked_employees
WHERE row_number_dept<=3;


-- 13.How can you identify employees whose salary is higher than their department’s average salary?

WITH employees_avg AS(
	SELECT emp_id,emp_name,dept,salary,
		AVG(salary) OVER (
			PARTITION BY dept
		) AS avg_salary_dept
	FROM employees
)
SELECT *
FROM employees_avg
WHERE salary>avg_salary_dept;

-- 14.How would you display both the minimum and maximum salary in each department alongside every employee row?

SELECT emp_id, emp_name, dept, salary,
	MAX(salary) OVER(
		PARTITION BY dept
	) AS max_dept_salary,
	MIN(salary) OVER(
		PARTITION BY dept
	) AS min_dept_salary
FROM employees;
