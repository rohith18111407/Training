-- Employees table
CREATE TABLE employees (
    id SERIAL PRIMARY KEY,       -- auto increment id
    name TEXT NOT NULL,
    salary NUMERIC(10,2) NOT NULL,
    department TEXT
);

INSERT INTO employees (name, salary, department) VALUES
('Alice', 40000, 'HR'),
('Bob', 45000, 'Finance'),
('Charlie', 50000, 'IT'),
('David', 55000, 'Finance'),
('Eva', 60000, 'HR'),
('Frank', 70000, 'IT');


SELECT *
FROM employees;



-- 1. Find the employees whose salary is greater than 20K

CREATE OR REPLACE PROCEDURE high_salary_emp()
LANGUAGE plpgsql AS $$
DECLARE rec RECORD;
BEGIN 
 	RAISE NOTICE 'Employees with salary greater than 20,000:';

	FOR rec IN
		SELECT id,name,salary,department
		FROM employees
		WHERE salary>20000
	LOOP
		RAISE NOTICE 'ID: %, NAME: %,SALARY: %,DEPARTMENT:%', rec.id,rec.name,rec.salary,rec.department;
	END LOOP;
END;
$$;
 
CALL high_salary_emp();

-- 2.give a bonus of 15000 for all the employees, pass the bonus value as a paramter

CREATE OR REPLACE PROCEDURE bonus_employees(bonus NUMERIC)
LANGUAGE plpgsql AS $$
DECLARE 
	rec RECORD;
BEGIN
	RAISE NOTICE 'Bonus of % amount to all employees:',bonus;

	UPDATE employees 
	SET salary=salary+bonus;

	FOR rec IN
		SELECT id,name,salary,department
		FROM employees
	LOOP 
		RAISE NOTICE 'ID: %, NAME: %,SALARY: %,DEPARTMENT:%', rec.id,rec.name,rec.salary,rec.department;
	END LOOP;
END;
$$;


CALL bonus_employees(15000);

-- 3. DELETE EMPLOYEE WITH Employee_id

CREATE OR REPLACE PROCEDURE delete_employees(emp_id INT)
LANGUAGE plpgsql AS $$
DECLARE 
	rec RECORD;
BEGIN
	RAISE NOTICE 'Delete of % employee id from employees:',emp_id;

	DELETE FROM employees
	WHERE id=emp_id;

	FOR rec IN
		SELECT id,name,salary,department
		FROM employees
	LOOP 
		RAISE NOTICE 'ID: %, NAME: %,SALARY: %,DEPARTMENT:%', rec.id,rec.name,rec.salary,rec.department;
	END LOOP;
END;
$$;

CALL delete_employees(1);


-- 4. Need to update the salary of a partcular employee 

CREATE OR REPLACE PROCEDURE update_salary_employees(emp_id INT,amount NUMERIC)
LANGUAGE plpgsql AS $$
DECLARE 
	rec RECORD;
BEGIN
	RAISE NOTICE 'salary of % amount to employee %:',amount,emp_id;

	UPDATE employees 
	SET salary=salary+amount
	WHERE id=emp_id;

	FOR rec IN
		SELECT id,name,salary,department
		FROM employees
	LOOP 
		RAISE NOTICE 'ID: %, NAME: %,SALARY: %,DEPARTMENT:%', rec.id,rec.name,rec.salary,rec.department;
	END LOOP;
END;
$$;


CALL update_salary_employees(3,15000);

