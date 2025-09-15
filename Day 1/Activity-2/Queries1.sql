-- Product margin band 
-- Join order_items → products. For each line, compute line margin = quantity*(unit_price - cost). 
-- Output order_item_id, product_id, margin_band as 'Loss' (<0), 'Low' (<100), 'Med' (<500), 'High' (>=500).

SELECT o.order_item_id, p.product_id, 
	(o.quantity*(o.unit_price - p.cost)) AS margin, 
	CASE
		WHEN (o.quantity*(o.unit_price - p.cost))<0 THEN 'Loss'
		WHEN (o.quantity*(o.unit_price - p.cost))<100 THEN 'Low'
		WHEN (o.quantity*(o.unit_price - p.cost))<500 THEN 'Med'
		ELSE 'High'
	END AS margin_band
FROM order_items o
JOIN products p
ON p.product_id=o.product_id;


-- Supplier quality class
-- suppliers.rating to label: >=4.5 'A', 4.0–4.49 'B', 3.5–3.99 'C', <3.5 'D'. 
-- Output supplier_id, supplier_name, rating_class.

SELECT supplier_id, supplier_name,
	CASE
		WHEN rating>=4.5 THEN 'A'
		WHEN rating>=4.0 AND rating<=4.49 THEN 'B'
		WHEN rating>=3.5 AND rating<=3.99 THEN 'C'
		ELSE 'D'
	END AS rating_class
FROM suppliers;


-- Order completeness flag
-- For each order, left join to order_items, payments, shipments. 
-- Output order_id, has_items, has_payment, has_shipment, completeness where completeness is 'Complete' if all three exist else 'Incomplete'.
 
SELECT o.order_id,
	CASE 
		WHEN oi.order_id IS NOT NULL THEN 'Yes' 
		ELSE 'No'
	END AS has_items,
	CASE 
		WHEN p.order_id IS NOT NULL THEN 'Yes'
		ELSE 'No'
	END AS has_payment,
	CASE
		WHEN s.order_id IS NOT NULL THEN 'Yes'
		ELSE 'No'
	END AS has_shipment,
	CASE 
		WHEN o.order_id=oi.order_id AND o.order_id=p.order_id AND o.order_id=s.order_id THEN 'Complete'
		ELSE 'Incomplete'
	END AS completeness
FROM orders o
LEFT JOIN order_items oi ON o.order_id=oi.order_id
LEFT JOIN payments p ON o.order_id=p.order_id
LEFT JOIN shipments s ON o.order_id=s.order_id


-- Category revenue buckets
-- For each order line joined through products→categories, compute line revenue and bucket: <500 'Small', 500–1999 'Medium', >=2000 'Large'. 
-- Output category_name, order_id, bucket.

SELECT c.category_name,oi.order_id,
	CASE
		WHEN (oi.quantity * oi.unit_price)<500 THEN 'Small'
		WHEN (oi.quantity * oi.unit_price)>=500 AND (oi.quantity * oi.unit_price)<=1999 THEN 'Medium'
		ELSE 'Large'
	END AS revenue_and_bucket
FROM order_items oi
LEFT JOIN products p ON p.product_id=oi.product_id
LEFT JOIN categories c ON c.category_id=p.category_id;

-- Return liability label
-- For each shipments joined to orders, label liability = 'Return-Cost' if status='Returned' and shipping_cost>0, else 'No-Return-Cost'

SELECT s.order_id,o.status,s.shipping_cost,
	CASE 
		WHEN o.status='Returned' AND s.shipping_cost>0 THEN 'Return-Cost'
		ELSE 'No-Return-Cost'
	END AS liability
FROM shipments s
LEFT JOIN orders o
ON s.order_id=o.order_id;


-- Customer email provider flag
-- From customers, flag provider as 'Gmail' if email LIKE '%@gmail.com', 'Outlook' for %@outlook.com, 'Yahoo' for %@yahoo.com, else 'Other'. 
-- Also include count of that customer’s orders using a join; output one row per order with the provider field.

SELECT 
    o.order_id,
    c.customer_id,
    c.customer_name,
    CASE
        WHEN c.email LIKE '%@gmail.com'   THEN 'Gmail'
        WHEN c.email LIKE '%@outlook.com' THEN 'Outlook'
        WHEN c.email LIKE '%@yahoo.com'   THEN 'Yahoo'
        ELSE 'Other'
    END AS provider,
    COUNT(o.order_id) OVER (PARTITION BY c.customer_id) AS customer_order_count
FROM customers c
JOIN orders o 
    ON c.customer_id = o.customer_id;

-- Order channel normalization
-- Map Marketplace to '3P', Web/Mobile App to '1P', In-Store to 'Store'. 
-- Return order_id, channel_norm.

SELECT *
FROM orders;

SELECT order_id,
	CASE 
		WHEN channel='Marketplace' THEN '3P'
		WHEN channel='Web' OR channel='Mobile App' THEN 'IP'
		ELSE 'Store'
	END AS channel_norm
FROM orders;

-- High vs Low AR
-- Join orders→payments; compute balance = item_total - paid_amount using order_items aggregation via join. 
-- Output order_id, balance_flag where balance > 100 → 'HighAR' else 'LowAR/Settled'.

SELECT o.order_id,SUM(oi.quantity*oi.unit_price*oi.discount) as balance, 
	CASE
		WHEN SUM(oi.quantity*oi.unit_price*oi.discount)>100 THEN 'HighAR'
		ELSE 'LowAR/Settled'
	END AS balance_flag
FROM orders o 
JOIN payments p ON o.order_id = p.order_id 
JOIN order_items oi ON o.order_id=oi.order_id
GROUP BY o.order_id;



