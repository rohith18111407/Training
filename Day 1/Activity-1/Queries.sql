SELECT *
FROM orders
WHERE amount>1000;

-- orders present in August

select * 
from orders o 
where EXTRACT(MONTH FROM o.order_date)=8;
 

SELECT status, COUNT(*) AS amount 
FROM orders 
group by status 
ORDER BY amount;

SELECT DISTINCT city
FROM  customers;

-- count of orders > 1
select customer_id , count(customer_id) as cust_count 
from orders 
group by customer_id having count(customer_id)>1;
 

select * 
from customers 
where name like '%a';

SELECT * 
FROM orders 
ORDER BY amount DESC 
LIMIT 3;

-- Top 3 orders

select * from orders
  order by amount DESC
  limit 3

select c.name, o.order_id, o.status, c.city
from customers c inner join orders o on c.customer_id=o.customer_id
where o.status='paid' and c.city in ('Bengaluru','Chennai');

-- Show all customers who placed at least one order, with their order IDs and amounts.

select c.name,c.customer_id, o.status, c.city
from customers c left join orders o on c.customer_id=o.customer_id;\

-- list customers who have not placed any order

SELECT c.customer_id, c.name,o.order_id
FROM customers c 
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS null;


SELECT c.customer_id, c.name,o.order_id,o.amount
FROM customers c 
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE c.city IN ('Delhi');

SELECT c.customer_id, c.name,o.order_id,o.amount
FROM customers c 
INNER JOIN orders o
ON c.customer_id = o.customer_id
WHERE c.city IN ('Delhi','Chennai')
AND o.amount>700;

-- Show all the details for orders with an amount > 800 but the customer name is null

SELECT c.customer_id, c.name,o.order_id,o.amount
FROM customers c 
RIGHT OUTER JOIN orders o
ON c.customer_id = o.customer_id
WHERE c.name IS NULL;

-- find customers with no orders, order with no customers
-- show all the customers and all the orders , even if they dont have a match
SELECT c.customer_id, c.name,o.order_id,o.amount
FROM customers c 
FULL JOIN orders o
ON c.customer_id = o.customer_id
WHERE c.name IS NULL
OR
o.order_id IS NULL;

-- All the custome details and order details where the name starts with a

SELECT c.customer_id, c.name,o.order_id,o.amount
FROM customers c 
FULL JOIN orders o
ON c.customer_id = o.customer_id
WHERE c.name LIKE 'A%';




-- CASE

SELECT o.order_id, o.amount,
       CASE
         WHEN o.amount < 500 THEN 'Small'
         WHEN o.amount < 1500 THEN 'Medium'
         ELSE 'Large'
       END AS order_size
FROM orders o;

	
select order_id, Case 
		when status ='paid' Then 'Completed'
		when status ='pending' Then 'Pending'
		when status ='cancelled' Then 'Customer Reject'
		End as cleaned_status
from orders;


select o.order_id, c.name,
	Case
		when c.city ='Bengaluru' Then 'One day delivery'
		else '2 day delivery'
		End as delivery_time
from orders o join customers c on o.customer_id = c.customer_id;


select count(*), city from 
customers 
group by city;

-- For each order, show the customer’s running total of amount.
 
SELECT c.name, o.order_date, o.amount,
       SUM(o.amount) OVER (
         PARTITION BY o.customer_id
         ORDER BY o.order_date
       ) AS running_total
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id;
 
select * from orders;
 

-- For each order, show how much the customer spent in their previous order.
 
SELECT c.name, o.order_id, o.amount,
       LAG(o.amount) OVER (
         PARTITION BY o.customer_id
         ORDER BY o.order_date
       ) AS prev_amount
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id;

