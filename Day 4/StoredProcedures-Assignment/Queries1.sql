-- 1.Write a stored procedure that prints each customer’s name along with the number of orders they have placed 
-- by joining customers and orders.

SELECT *
FROM customers;

SELECT *
FROM orders;

CREATE OR REPLACE PROCEDURE proc_customer_orders()
LANGUAGE plpgsql AS $$
DECLARE 
	rec RECORD;
BEGIN
	FOR rec IN
		SELECT c.customer_id,c.full_name,COUNT(o.customer_id) AS no_of_orders
		FROM customers c
		JOIN orders o ON c.customer_id=o.customer_id
		GROUP BY c.customer_id
	LOOP
		RAISE NOTICE 'customer_name: %, no. of orders: %',rec.full_name,rec.no_of_orders;
	END LOOP;
END;
$$;

CALL proc_customer_orders();

-- 2.Write a stored procedure that returns the total amount paid per customer 
-- by joining customers, orders, payments, and grouping by customer.

SELECT *
FROM orders;

SELECT *
FROM payments;

SELECT *
FROM customers;

CREATE OR REPLACE PROCEDURE proc_amount_customer_pays()
LANGUAGE plpgsql AS $$
DECLARE 
	rec RECORD;
BEGIN
	FOR rec IN 
		SELECT c.full_name, SUM(p.amount) AS total_amount
		FROM customers c
		JOIN orders o ON c.customer_id=o.customer_id
		JOIN payments p ON o.order_id=p.order_id
		GROUP BY c.customer_id
	LOOP
		RAISE NOTICE 'customer name: %, total amount paid: %',rec.full_name,rec.total_amount;
	END LOOP;
END;
$$;

CALL proc_amount_customer_pays();

-- 3.Write a stored procedure that lists all order lines with customer name, product name, quantity, and extended amount 
-- by joining orders, customers, order_items, and products.

CREATE OR REPLACE PROCEDURE proc_list_orders()
LANGUAGE plpgsql AS $$
DECLARE 
	rec RECORD;
BEGIN
	FOR rec IN
		SELECT c.full_name,p.product_name,oi.quantity,(oi.quantity*oi.unit_price) AS extended_amount 
		FROM customers c
		JOIN orders o ON c.customer_id=o.customer_id
		JOIN order_items oi ON oi.order_id=o.order_id
		JOIN products p ON oi.product_id=p.product_id
	LOOP
		RAISE NOTICE 'customer_name: %, product_name: %, quantity: %, extended_amount: %',rec.full_name,rec.product_name,rec.quantity,rec.extended_amount;
	END LOOP;
END;
$$;

CALL proc_list_orders();

-- 4.Write a stored procedure that shows the top three products by revenue using a join between order_items and products.

SELECT *
FROM products;

SELECT *
FROM order_items;

CREATE OR REPLACE PROCEDURE proc_top3_prod_rev()
LANGUAGE plpgsql AS $$
DECLARE 
	rec RECORD;
BEGIN
	FOR rec IN
		SELECT p.product_name,SUM(oi.quantity*oi.unit_price) AS revenue
		FROM products p
		JOIN order_items oi ON oi.product_id=p.product_id
		GROUP BY p.product_id
		LIMIT 3
	LOOP
		RAISE NOTICE 'Product name: %, Revenue: %',rec.product_name,rec.revenue;
	END LOOP;
END;
$$;

CALL proc_top3_prod_rev();

	
-- 5.Write a stored procedure that lists all orders that have no payments recorded by left joining orders with payments.

CREATE OR REPLACE PROCEDURE proc_orders_without_payments()
LANGUAGE plpgsql AS $$
DECLARE 
	rec RECORD;
BEGIN
	FOR rec IN 
		SELECT o.order_id
		FROM orders o
		LEFT JOIN payments p ON o.order_id=p.order_id
		WHERE p.payment_id IS NULL
	LOOP
		RAISE NOTICE 'Order id: % is without payment',rec.order_id;
	END LOOP;
END;
$$;

CALL proc_orders_without_payments();

-- 6.Write a stored procedure that prints each order’s shipping carrier and tracking number along with the customer’s city 
-- by joining shipments, orders, and customers.

SELECT *
FROM shipments;

SELECT *
FROM orders;

SELECT *
FROM customers;

CREATE OR REPLACE PROCEDURE proc_order_track()
LANGUAGE plpgsql AS $$
DECLARE
	rec RECORD;
BEGIN
	FOR rec In
		SELECT s.carrier,s.tracking_no,c.city
		FROM shipments s
		JOIN orders o ON o.order_id=s.order_id
		JOIN customers c ON c.customer_id=o.customer_id
	LOOP
		RAISE NOTICE 'carrier: %, tracking_no: %, city: %',rec.carrier,rec.tracking_no,rec.city;
	END LOOP;
END;
$$;

CALL proc_order_track();

-- 7.Write a stored procedure that increases the price of all products supplied by a given supplier by a given percentage 
-- using an update with a join through the supplier id.

SELECT *
FROM suppliers;

SELECT *
FROM products;

CREATE OR REPLACE PROCEDURE proc_increase_prod_price(p_supplier_id INT,p_percent NUMERIC)
LANGUAGE plpgsql AS $$
BEGIN
	UPDATE products 
	SET price=price+(price*p_percent*0.01)
	WHERE supplier_id=p_supplier_id;

	RAISE NOTICE 'Product price increased successfully';
END;
$$;

CALL proc_increase_prod_price(1,10);
	
-- 8.Write a stored procedure that marks orders as “delivered” if a shipment exists and 
-- the shipped date is at least three days old by joining orders with shipments.

SELECT *
FROM orders;

SELECT *
FROM shipments;

CREATE OR REPLACE PROCEDURE proc_order_status_update()
LANGUAGE plpgsql AS $$
BEGIN
	UPDATE orders
	SET status='delivered'
	WHERE order_id IN 
		(
			SELECT o.order_id
			FROM orders o
			JOIN shipments s ON o.order_id=s.order_id
			WHERE s.shipment_id IS NOT NULL AND s.shipped_on <= CURRENT_DATE - INTERVAL '3 days'
		);

	RAISE NOTICE 'Order status has been upgraded';
END;
$$;

CALL proc_order_status_update();

-- 9.Write a stored procedure that deletes all cancelled orders and their order items in a transaction 
-- by joining orders to order_items to find dependent rows first.

SELECT *
FROM orders;

SELECT *
FROM order_items;

CREATE OR REPLACE PROCEDURE proc_delete_cancelled_ord()
LANGUAGE plpgsql AS $$
DECLARE 
	rec RECORD;
BEGIN
	FOR rec IN
		SELECT order_id 
		FROM orders 
		WHERE status='cancelled'
	LOOP
		DELETE FROM orders WHERE order_id=rec.order_id;
		DELETE FROM order_items WHERE order_id=rec.order_id;
	END LOOP;
END;
$$;

CALL proc_delete_cancelled_ord();
	
