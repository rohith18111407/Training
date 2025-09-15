-- Orders with Online/Offline flag
-- List order_id, order_date, channel, online_flag where online_flag = 'Online' for (Web,Mobile App,Marketplace) else 'Offline'.

SELECT *
FROM orders;

SELECT order_id,order_date,channel,
	CASE 
		WHEN channel IN ('Web','Mobile App','Marketplace') THEN 'Online'
		ELSE 'Offline'
	END AS online_flag
FROM orders;


-- Payment status per order
-- Show order_id, has_payment where has_payment = 'Paid' if a row exists in payments, else 'Unpaid'.

SELECT o.order_id,
	CASE 
		WHEN p.order_id IS NOT NULL THEN 'Paid'
		ELSE 'Unpaid'
	END AS has_payment
FROM orders o
LEFT JOIN payments p
ON o.order_id=p.order_id
ORDER BY o.order_id;


-- Discount tier per order item
-- Return order_item_id, order_id, discount, discount_tier as 'None' (0), 'Low' (<=0.05), 'Medium' (<=0.10), 'High' (>0.10).

SELECT *
FROM order_items;

SELECT order_item_id, order_id, discount,
	CASE
		WHEN discount=0 THEN 'None'
		WHEN discount<=0.05 THEN 'Low'
		WHEN discount<=0.10 THEN 'Medium'
		ELSE 'High'
	END AS discount_tier
FROM order_items;

-- Product availability by supplier city
-- For each supplier and their products, show supplier_name, city, product_id, product_name and is_local = 'Local' if supplier.city = 'Bengaluru' else 'Non-local'.

SELECT s.supplier_name,s.city,p.product_id,p.product_name,
	CASE 
		WHEN s.city='Bengaluru' THEN 'Local'
		ELSE 'Non-Local'
	END AS is_local
FROM suppliers s
LEFT JOIN products p
ON s.supplier_id=p.supplier_id;


-- Order success label
-- Join orders with shipments. 
-- Output order_id, status, shipping_present, success_label where
-- shipping_present = 'Yes' if a shipment exists else 'No'
-- success_label = 'Success' if status IN ('Shipped','Delivered') else 'Not Successful'.

SELECT o.order_id,o.status,
	CASE 
		WHEN s.order_id IS NOT NULL THEN 'Yes'
		ELSE 'No'
	END AS shipping_present,
	CASE
		WHEN o.status IN ('Shipped','Delivered') THEN 'Success'
		ELSE 'Not Successful'
	END AS success_label
FROM orders o
LEFT JOIN shipments s
ON o.order_id=s.order_id
ORDER BY o.order_id;


-- Payment method category
-- For paid orders, show order_id, payment_method, method_category where UPI/COD/Wallet → 'AltPay', Credit/Debit → 'Card', NetBanking → 'NetBanking'.

SELECT *
FROM payments;

SELECT order_id,payment_method,
	CASE 
		WHEN payment_method IN ('UPI','COD','Wallet') THEN 'AltPay'
		WHEN payment_method IN ('Credit Card','Debit Card') THEN 'Card'
		ELSE 'NetBanking'
	END AS method_category
FROM payments;

-- Customer activity label
-- For each customer joined to orders (left join), return customer_id, customer_name, activity where
-- no orders → 'No Orders'
-- has orders but none Delivered → 'Active (No Deliveries)'
-- at least one Delivered → 'Active (Delivered)'.

SELECT *
FROM orders;

SELECT 
    c.customer_id,
    c.customer_name,
    CASE
        WHEN COUNT(o.order_id) = 0 THEN 'No Orders'
        WHEN SUM(CASE WHEN o.status = 'Delivered' THEN 1 ELSE 0 END) > 0 
            THEN 'Active (Delivered)'
        ELSE 'Active (No Deliveries)'
    END AS activity
FROM customers c
LEFT JOIN orders o 
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id;

-- Channel vs Status matrix (row per order)
-- Return order_id, channel, status_group where status_group = 'Completed' for Delivered, 'In-Progress' for Placed/Paid/Shipped, 'Negative' for Returned/Cancelled.

SELECT *
FROM orders;

SELECT order_id,channel,
	CASE 
		WHEN status='Delivered' THEN 'Completed'
		WHEN status IN ('Placed','Paid','Shipped') THEN 'In-Progress'
		ELSE 'Negative'
	END AS status_group
FROM orders;






