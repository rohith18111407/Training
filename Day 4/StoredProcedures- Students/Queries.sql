-- 1.Write a stored procedure to print a simple welcome message from the database.

CREATE OR REPLACE PROCEDURE welcome_msg()
LANGUAGE plpgsql AS $$
BEGIN
	RAISE NOTICE 'Welcome Everyone! Greetings';
END;
$$;

CALL welcome_msg();

-- 2.Write a stored procedure to add a new student into the students table by passing their name and email.

SELECT *
FROM students;

CREATE OR REPLACE PROCEDURE add_student(p_full_name TEXT,p_email TEXT)
LANGUAGE plpgsql AS $$
BEGIN
	INSERT INTO students(full_name,email,join_date,status)
	VALUES(p_full_name,p_email,CURRENT_DATE,'active');
END;
$$;

CALL add_student('Abraham','abraham@gmail.com');

-- 3.Write a stored procedure to update the status of a student when their email address is given as input.

CREATE OR REPLACE PROCEDURE status_update(p_email TEXT)
LANGUAGE plpgsql AS $$
BEGIN
	UPDATE students
	SET status='new'
	WHERE email=p_email;
END;
$$;

SELECT *
FROM students;

CALL status_update('alice@example.com');


-- 4.Write a stored procedure that inserts a new course into the courses table only if the course code does not already exist.

SELECT *
FROM courses;

CREATE OR REPLACE PROCEDURE new_course(p_course_code TEXT,p_title TEXT,p_fee NUMERIC,p_seats INT)
LANGUAGE plpgsql AS $$
BEGIN
	IF EXISTS(SELECT 1 FROM courses WHERE course_code=p_course_code) THEN
		RAISE NOTICE 'Course with code % already exists. No insertion done.', p_course_code;
	ELSE
		INSERT INTO courses(course_code,title,fee,seats)
		VALUES(p_course_code,p_title,p_fee,p_seats);
	END IF;
END;
$$;

CALL new_course('DBMS101', 'Database Systems',5999, 4);

	


-- 5.Write a stored procedure to enroll a student into a course by passing the student id and course id.

CREATE OR REPLACE PROCEDURE student_enroll(p_student_id INT, p_course_id INT)
LANGUAGE plpgsql AS $$
DECLARE
	v_seats_left INT;
BEGIN
	SELECT seats INTO v_seats_left
	FROM courses
	WHERE course_id=p_course_id;

	IF v_seats_left <= 0 THEN 
		RAISE EXCEPTION 'No seats available for course_id %',p_course_id;
	END IF;

    INSERT INTO enrollments(student_id, course_id, enrolled_on, grade, payment_status)
    VALUES (p_student_id, p_course_id, CURRENT_DATE, NULL, 'pending');


	UPDATE courses
	SET seats=seats-1
	WHERE course_id=p_course_id;

	INSERT INTO audit_log(action, details)
    VALUES ('ENROLLMENT',
            'Student '|| p_student_id::INT || ' successfully enrolled in Course '|| p_course_id::INT);

	RAISE NOTICE 'Student % successfully enrolled in Course %', p_student_id, p_course_id;
END;
$$;

CALL student_enroll(5, 3);

SELECT * FROM enrollments WHERE student_id = 5 AND course_id = 3;

SELECT course_id, seats FROM courses WHERE course_id = 3;

SELECT * FROM audit_log ORDER BY created_at DESC;

-- 6.Write a stored procedure that enrolls a student into a course only if the student is active and the course has available seats.

SELECT *
FROM students;

CREATE OR REPLACE PROCEDURE active_student_enroll(p_student_id INT, p_course_id INT)
LANGUAGE plpgsql AS $$
DECLARE
	v_seats_left INT;
	v_status TEXT;
BEGIN
	SELECT seats INTO v_seats_left
	FROM courses
	WHERE course_id=p_course_id;

	SELECT status INTO v_status
	FROM students
	WHERE student_id=p_student_id;

	IF v_seats_left <= 0 THEN 
		RAISE EXCEPTION 'No seats available for course_id %',p_course_id;
	END IF;

	IF v_status='on-hold' OR v_status='alumni' THEN 
		RAISE EXCEPTION 'Student % is not in active status',p_student_id;
	END IF;
	

    INSERT INTO enrollments(student_id, course_id, enrolled_on, grade, payment_status)
    VALUES (p_student_id, p_course_id, CURRENT_DATE, NULL, 'pending');


	UPDATE courses
	SET seats=seats-1
	WHERE course_id=p_course_id;

	INSERT INTO audit_log(action, details)
    VALUES ('ENROLLMENT',
            'Student '|| p_student_id::INT || ' successfully enrolled in Course '|| p_course_id::INT);

	RAISE NOTICE 'Student % successfully enrolled in Course %', p_student_id, p_course_id;
END;
$$;

SELECT *
FROM students;

SELECT *
FROM enrollments;

CALL active_student_enroll(1, 4);

SELECT * FROM enrollments WHERE student_id = 1 AND course_id = 4;

SELECT course_id, seats FROM courses WHERE course_id = 4;

SELECT * FROM audit_log ORDER BY created_at DESC;

-- 7.Write a stored procedure to record a payment made by a student for a course.

SELECT *
FROM courses;

SELECT *
FROM payments;

SELECT *
FROM enrollments;

SELECT * FROM audit_log ORDER BY created_at DESC;


CREATE OR REPLACE PROCEDURE payment_record(p_student_id INT, p_course_id INT,p_amount NUMERIC,p_method TEXT)
LANGUAGE plpgsql AS $$
DECLARE
	v_course_fee NUMERIC;
	
BEGIN

	SELECT fee INTO v_course_fee
	FROM courses
	WHERE course_id=p_course_id;
	
	IF p_amount<v_course_fee OR p_amount>v_course_fee THEN
		RAISE EXCEPTION 'Course fee: %, Amount paid: %',v_course_fee,p_amount;
	END IF;

	INSERT INTO payments(student_id, course_id, amount, paid_on, method)
    VALUES (p_student_id, p_course_id, p_amount, CURRENT_DATE, p_method);

	UPDATE enrollments
    SET payment_status = 'paid'
    WHERE student_id = p_student_id AND course_id = p_course_id;

	INSERT INTO audit_log(action, details)
    VALUES ('PAYMENT',
            'Student '|| p_student_id::INT || ' paid '|| p_amount::NUMERIC || ' for Course '|| p_course_id::INT);

	RAISE NOTICE 'Payment of % recorded for Student % in Course %', p_amount, p_student_id, p_course_id;
END;
$$;


CALL payment_record(1,2,100,'upi');

CALL payment_record(1,2,5000,'upi');


-- 8.Write a stored procedure that checks the total payments made by a student for a course and updates the payment status as “paid” if the fee is covered, otherwise marks it as “partial.”


CREATE OR REPLACE PROCEDURE payment_record_check(p_student_id INT, p_course_id INT,p_amount NUMERIC,p_method TEXT)
LANGUAGE plpgsql AS $$
DECLARE
	v_course_fee NUMERIC;
	
BEGIN

	SELECT fee INTO v_course_fee
	FROM courses
	WHERE course_id=p_course_id;
	
	IF p_amount>v_course_fee THEN
		RAISE EXCEPTION 'Course fee: %, Amount paid: %',v_course_fee,p_amount;
	END IF;

	IF p_amount=v_course_fee THEN 
		UPDATE enrollments
	    SET payment_status = 'paid'
	    WHERE student_id = p_student_id AND course_id = p_course_id;
	END IF;

	IF p_amount<v_course_fee THEN 
		UPDATE enrollments
	    SET payment_status = 'partial'
	    WHERE student_id = p_student_id AND course_id = p_course_id;
	END IF;

	INSERT INTO payments(student_id, course_id, amount, paid_on, method)
    VALUES (p_student_id, p_course_id, p_amount, CURRENT_DATE, p_method);

	
	INSERT INTO audit_log(action, details)
    VALUES ('PAYMENT',
            'Student '|| p_student_id::INT || ' paid '|| p_amount::NUMERIC || ' for Course '|| p_course_id::INT);

	RAISE NOTICE 'Payment of % recorded for Student % in Course %', p_amount, p_student_id, p_course_id;
END;
$$;

SELECT *
FROM courses;

SELECT *
FROM payments;

SELECT *
FROM enrollments;

SELECT * FROM audit_log ORDER BY created_at DESC;


CALL payment_record_check(3,3,6000,'upi');


-- 9.Write a stored procedure to list and print the names of all students enrolled in a given course.

SELECT *
FROM students;

SELECT *
FROM enrollments;

CREATE OR REPLACE PROCEDURE list_students_in_course(p_course_id INT)
LANGUAGE plpgsql AS $$
DECLARE
	rec RECORD;
BEGIN
	RAISE NOTICE 'Students enrolled in course ID %:', p_course_id;

    FOR rec IN
        SELECT s.full_name
        FROM students s
        INNER JOIN enrollments e ON s.student_id = e.student_id
        WHERE e.course_id = p_course_id
    LOOP
        RAISE NOTICE ' - %', rec.full_name;
    END LOOP;

    IF NOT FOUND THEN
        RAISE NOTICE 'No students enrolled in this course.';
    END IF;
END;
$$;

CALL list_students_in_course(1);

SELECT *
FROM courses;

-- 10.Write a stored procedure to increase the fee of all courses by a given percentage.

SELECT *
FROM courses;

CREATE OR REPLACE PROCEDURE fee_increase(p_percent NUMERIC)
LANGUAGE plpgsql AS $$
BEGIN
	UPDATE courses 
	SET fee=fee+(fee*p_percent*0.01);

	INSERT INTO audit_log(action, details)
    VALUES ('FEE INCREASE',
            'Hike in fees of every courses by '||p_percent::INT||'%');
END;
$$;

CALL fee_increase(10);

	
-- 11.Write a stored procedure to update the number of seats for a course, but ensure that the seats are never set below zero.

CREATE OR REPLACE PROCEDURE update_seats(p_seats INT,p_course_id INT)
LANGUAGE plpgsql AS $$
BEGIN
	IF p_seats<0 THEN 
		RAISE EXCEPTION 'seats cannot be less than 0';
	END IF;

	IF EXISTS(SELECT 1 FROM courses WHERE course_id=p_course_id) THEN
		UPDATE courses
		SET seats=p_seats
		WHERE course_id=p_course_id;
	ELSE
		RAISE EXCEPTION '% does not exists in courses',p_course_id;
	END IF;
END;
$$;

SELECT *
FROM courses;

CALL update_seats(20,7);



-- 12 Write a stored procedure to withdraw a student from a course by deleting the corresponding enrollment.
 
SELECT * FROM enrollments;
SELECT * FROM students;
SELECT * FROM courses;
 
CREATE OR REPLACE PROCEDURE withdraw_student_from_course(p_student_email TEXT, p_course_code TEXT)
LANGUAGE plpgsql AS $$
DECLARE
    v_student_id INT;
    v_course_id  INT;
BEGIN
 
    SELECT student_id INTO v_student_id FROM students WHERE email = p_student_email;
    SELECT course_id INTO v_course_id FROM courses WHERE course_code = p_course_code;
 
    DELETE FROM enrollments WHERE student_id = v_student_id AND course_id = v_course_id;
 
    IF NOT FOUND THEN
        RAISE NOTICE 'No enrollment found for % in course %', p_student_email, p_course_code;
    ELSE
        RAISE NOTICE 'Enrollment removed for % from course %', p_student_email, p_course_code;
    END IF;
END;
$$;

CALL withdraw_student_from_course('alice@example.com','PY101');

--13) Write a stored procedure to assign or update a grade for a student in a specific course.

CREATE OR REPLACE PROCEDURE grade_upgrade(p_student_id INT,p_course_id INT,p_grade TEXT)
LANGUAGE plpgsql AS $$
BEGIN
	UPDATE enrollments 
	SET grade=p_grade
	WHERE student_id=p_student_id AND course_id=p_course_id;

	RAISE NOTICE 'Grade upgraded to % successfully for student id % in course id %',p_grade,p_student_id,p_course_id;
END;
$$;

SELECT *
FROM enrollments;

CALL grade_upgrade(1,1,'A');
 
--14) Write a stored procedure that promotes students to alumni status 
--if all their course enrollments have been paid in full.
 
select * from students;

select * from enrollments;

CREATE OR REPLACE PROCEDURE update_student_status()
LANGUAGE plpgsql AS $$
BEGIN
	UPDATE students s
	SET status='active'
	WHERE s.status <> 'alumni'
	AND NOT EXISTS 
	(
		SELECT 1
		FROM enrollments e
		WHERE e.student_id = s.student_id
		AND e.payment_status<>'paid'
	);

	INSERT INTO audit_log(action, details)
    VALUES ('PROMOTION', 'Promoted students with all enrollments paid to alumni status');

    RAISE NOTICE 'Students with all enrollments paid have been promoted to alumni.';
END;
$$;

CALL update_student_status();


--15) Write a stored procedure to add a new student and also insert a record into an audit log table.

SELECT *
FROM students;

CREATE OR REPLACE PROCEDURE insert_student(p_full_name TEXT,p_email TEXT,p_status TEXT)
LANGUAGE plpgsql AS $$
DECLARE
	new_student_id INT;
BEGIN
	INSERT INTO students(full_name,email,join_date,status)
	VALUES(p_full_name,p_email,CURRENT_DATE,p_status)
	RETURNING student_id INTO new_student_id;

	RAISE NOTICE 'Student with student id % has been inserted successfully',new_student_id;
	
	INSERT INTO audit_log(action, details)
    VALUES ('NEW STUDENT', 'New Student with student id '||new_student_id||' has been inserted into students table.');
END;
$$;

CALL insert_student('John','john@gmail.com','new');


 
--16) Write a stored procedure to transfer a student from one course to another and record the transfer in the audit log.
SELECT *
FROM enrollments;

CREATE OR REPLACE PROCEDURE student_transfer_course(p_student_id INT,p_old_course_id INT,p_new_course_id INT)
LANGUAGE plpgsql AS $$
DECLARE
	v_enroll_id INT;
BEGIN
	SELECT enrollment_id INTO v_enroll_id
	FROM enrollments
	WHERE student_id=p_student_id AND course_id=p_old_course_id;

	IF NOT FOUND THEN 
		RAISE EXCEPTION 'No Enrollment id found with student id % and course id %',p_student_id,p_old_course_id;
	END IF;

	UPDATE enrollments
	SET course_id=p_new_course_id
	WHERE enrollment_id=v_enroll_id;

	INSERT INTO audit_log(action,details)
	VALUES('STUDENT COURSE TRANSFER','Student id '||p_student_id::INT||' transferred from course id '|| p_old_course_id || 'to course id '||p_new_course_id||' successfully');
END;
$$;

CALL student_transfer_course(2,1,2);

SELECT * FROM audit_log;
 

--17 Write a stored procedure to add a payment for a student, then immediately recalculate and update the payment status for that course.

SELECT *
FROM students;

SELECT *
FROM payments;

SELECT *
FROM enrollments;

SELECT *
FROM courses;
 
CREATE OR REPLACE PROCEDURE add_payment(
    p_student_id INT,
    p_course_id INT,
    p_amount NUMERIC(10,2),
    p_method TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO payments (student_id, course_id, amount, method)
    VALUES (p_student_id, p_course_id, p_amount, p_method);
	
    WITH totals AS (
        SELECT p.student_id, p.course_id, SUM(p.amount) AS total_paid, c.fee
        FROM payments p
        JOIN courses c ON c.course_id = p.course_id
        WHERE p.student_id = p_student_id AND p.course_id = p_course_id
        GROUP BY p.student_id, p.course_id, c.fee
    )
    UPDATE enrollments e
    SET payment_status = 
	CASE
        WHEN t.total_paid >= t.fee THEN 'paid'
        WHEN t.total_paid > 0 THEN 'partial'
        ELSE 'pending'
    END
    FROM totals t
    WHERE e.student_id = t.student_id AND e.course_id = t.course_id;
END;
$$;

 
CALL add_payment(1, 1, 5000, 'upi');
 
 
--18 Write a stored procedure that applies a discount to the fees of all courses taught by instructors from a specific department.
 
create or replace procedure apply_discount(deptname text)
language plpgsql as $$
begin
	update courses 
	set fee=fee-(fee*10/100) 
	where course_id in
	(
		select ci.course_id 
		from course_instructors ci
		join instructors i 
		on ci.instructor_id=i.instructor_id 
		where i.dept=deptname
	);

	raise notice 'discount applied and price changed';
end;
$$;
 
call apply_discount('Data');

SELECT *
FROM instructors;

select ci.course_id 
from course_instructors ci
join instructors i 
on ci.instructor_id=i.instructor_id 
where i.dept='Data';

SELECT *
FROM courses;
 
--19 Write a stored procedure to put a student on hold if they have any course enrollment that is still pending payment.
 
create or replace procedure put_hold(studentid int)
language plpgsql as $$
begin
	update students s 
	set status='on-hold'
	where s.student_id=studentid and s.student_id in 
	(
		select student_id 
		from enrollments 
		where payment_status='pending'
	);
	
	raise notice 'Student status updated';
end;
$$;
 
call put_hold(5);

SELECT *
FROM students;
 
--20 Write a stored procedure to count the number of enrollments for a given course and print the result.
 
create or replace procedure calc_count(courseid int)
language plpgsql as $$
declare 
	enrollment_count int;
begin
	select count(enrollment_id) into enrollment_count 
	from enrollments 
	group by course_id 
	having course_id=courseid;
	
	raise notice 'No. of students for the given course is %',enrollment_count;
end;
$$;
 
call calc_count(1);

 
-- 21 Write a stored procedure to upsert a student record such that if the email exists it updates the student name, 
-- otherwise it inserts a new student.

CREATE OR REPLACE PROCEDURE upsert_student(in_name text,in_email text)
LANGUAGE plpgsql AS $$
BEGIN
	insert into students(full_name,email,join_date,status)
	values(in_name,in_email,CURRENT_DATE,'active')
	on conflict(email)
	do update
	set full_name = in_name,join_date = excluded.join_date,status = excluded.status;
END;
$$;
 
call upsert_student('Tim Cook new','timcook@gmail.com');

select * 
from students;
 
-- 22 Write a stored procedure to clear all grades for a particular course by setting them to NULL.

CREATE OR REPLACE PROCEDURE clearall_grades(in_course_id integer)
LANGUAGE plpgsql AS $$
BEGIN
	update enrollments 
	set grade = null
	where course_id = in_course_id;

	raise notice 'Updated successfully';
END;
$$;
 
call clearall_grades(1);

select * from enrollments;
 
-- 23 Write a stored procedure to update the number of seats for a course 
-- but prevent reducing the seats below the current number of enrollments.

CREATE OR REPLACE PROCEDURE update_seat_numbers(in_course_id integer,nos integer)
LANGUAGE plpgsql AS $$
BEGIN
	if nos < (
				select seats 
				from courses 
				where course_id = in_course_id
			) then
		raise notice 'Cannot reduce nos';
	else
		update courses 
		set seats = nos 
		where course_id = in_course_id;
	end if;
END;
$$;
 
call update_seat_numbers(4,10);

call update_seat_numbers(6,20);

select * from courses;

 
-- 24 Write a stored procedure to safely delete a course only if there are no students enrolled in it.

CREATE OR REPLACE PROCEDURE delete_course(in_course_id integer)
LANGUAGE plpgsql AS $$
declare
	enrollment_count integer;
BEGIN
	select count(course_id) into enrollment_count 
	from enrollments 
	where course_id = in_course_id;

	if enrollment_count=0 then
		delete from courses where course_id = in_course_id;
	else
		raise notice 'Students enrolled in this course...You cannot delete it';
	end if;
END;
$$;

SELECT *
FROM enrollments;
 
call delete_course(1);

call delete_course(7);

SELECT *
FROM courses;

-- 25 Write a stored procedure that enrolls a student into a course and records their payment in a single transaction, 
-- rolling back if any step fails.

create or replace procedure proc_25q(sid int, cid int, payment_method text)
language plpgsql as $$
declare
	fees int;
	newly_enrolled int;
begin
	begin
		select fee into fees from courses where course_id=cid;
 
		insert into enrollments(student_id, course_id, enrolled_on, grade, payment_status) values (sid, cid, now(), null,'pending') returning enrollment_id into newly_enrolled;
		insert into payments(student_id, course_id, amount, paid_on, method) values(sid,cid, fees,now(), payment_method);
		update enrollments set payment_status = 'paid' where enrollment_id = newly_enrolled;
	exception when others then
		raise notice 'error: %',sqlerrm;
	end;
end $$;
 
call proc_25q(9,6,'upi');

CREATE OR REPLACE PROCEDURE enroll_and_pay(
    p_student_id INT,
    p_course_id INT,
    p_amount NUMERIC,
    p_method TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Start a transaction block
    BEGIN
        -- 1. Insert into enrollments (if not already enrolled)
        INSERT INTO enrollments(student_id, course_id, enrolled_on, grade, payment_status)
        VALUES (p_student_id, p_course_id, CURRENT_DATE, NULL, 'pending')
        ON CONFLICT (student_id, course_id) DO NOTHING; -- prevents duplicate enrollments

        -- 2. Insert into payments
        INSERT INTO payments(student_id, course_id, amount, paid_on, method)
        VALUES (p_student_id, p_course_id, p_amount, CURRENT_DATE, p_method);

        -- 3. Update enrollment payment_status if payment >= course fee
        UPDATE enrollments e
        SET payment_status = CASE 
                                WHEN (
                                    SELECT COALESCE(SUM(amount),0) 
                                    FROM payments 
                                    WHERE student_id = p_student_id AND course_id = p_course_id
                                ) >= (
                                    SELECT fee FROM courses WHERE course_id = p_course_id
                                )
                                THEN 'paid'
                                ELSE 'partial'
                             END
        WHERE e.student_id = p_student_id AND e.course_id = p_course_id;

    EXCEPTION
        WHEN OTHERS THEN
            -- Rollback on any error
            RAISE NOTICE 'Error occurred: %, rolling back transaction', SQLERRM;
            ROLLBACK;
            RETURN;
    END;

    COMMIT;
END;
$$;
 
CALL enroll_and_pay(1, 4, 5000, 'card');
 
CALL enroll_and_pay(2, 2, 5000, 'upi');

SELECT * FROM enrollments;
SELECT * FROM payments;
SELECT * FROM students;
SELECT * FROM courses;
 