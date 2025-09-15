-- Shipment SLA breach
-- For shipped orders, compute hours from shipped_date to delivery_date. 
-- Label sla = 'Breach' if >96 hours, else 'Met'. 
-- Return order_id, shipper, sla.

SELECT *
FROM shipments;

SELECT order_id,shipper,
	CASE 
		WHEN EXTRACT(EPOCH FROM (delivery_date-shipped_date))/3600>96 THEN 'Breach'
		ELSE 'Met'
	END AS sla
FROM shipments
WHERE shipped_date IS NOT NULL
AND delivery_date IS NOT NULL;

-- Upsell indicator on line
-- Join order_items→products. 
-- If unit_price > products.price then 'Upsell', if equal 'List', if lower 'Discounted'. 
-- Return order_item_id, product_id, price_type.

SELECT o.order_item_id,p.product_id,
	CASE 
		WHEN o.unit_price>p.price THEN 'Upsell'
		WHEN o.unit_price=p.price THEN 'List'
		ELSE 'Discounted'
	END AS price_type
FROM order_items o
LEFT JOIN products p
ON o.product_id=p.product_id;

-- City fulfillment direction
-- From shipments, if origin_city = destination_city then 'Intra-city', else 'Inter-city'. 
-- Return order_id, route_type.
 
SELECT order_id,
	CASE 
		WHEN origin_city=destination_city THEN 'Intra-city'
		ELSE 'Inter-city'
	END AS route_type
FROM shipments;


-- Order freshness vs status
-- For each order, label freshness = 'Recent' if order_date >= NOW() - INTERVAL '30 days', else 'Older'. 
-- Combine with status to produce a priority_note:
-- Recent + not Delivered/Cancelled → 'Priority Follow-up'
-- Recent + Delivered → 'OK'
-- Older + not Delivered/Cancelled → 'Backlog'
-- else 'Archive'. 
-- Return order_id, priority_note.


SELECT *
FROM orders;

SELECT order_id, 
	CASE
		WHEN order_date>=NOW() - INTERVAL '30 days' AND status NOT IN ('Delivered','Cancelled') THEN 'Priority Follow-up'
		WHEN order_date>=NOW() - INTERVAL '30 days' AND status='Delivered' THEN 'OK'
		WHEN order_date<NOW() - INTERVAL '30 days' AND status NOT IN ('Delivered','Cancelled') THEN 'Backlog'
		ELSE 'Archive'
	END AS priority_note
FROM orders;


-- Customer home region (simple CASE)
-- Map state to regions: 'South' for KA/TN/TS/KL/AP, 'West' for MH/GJ, 'North' for DL/UP/RJ, 'East' for WB, 'Central' for MP, else 'Other'. 
-- Return customer_id, state, region.


SELECT *
FROM customers;

SELECT customer_id,state,
	CASE
		WHEN state IN ('KA,TN','TS','KL','AP') THEN 'South'
		WHEN state IN ('MH','GJ') THEN 'West'
		WHEN state IN ('DL','UP','RJ') THEN 'North'
		WHEN state='WB' THEN 'East'
		WHEN state='MP' THEN 'Central'
		ELSE 'Other'
	END AS region
FROM customers;

-- Delivered vs Paid consistency
-- Return orders that are Delivered but have no payment row, with a consistency = 'Mismatch' else 'OK'. 
-- Output order_id, consistency.

SELECT *
FROM orders;

SELECT o.order_id,
	CASE 
		WHEN status='Delivered' AND p.order_id IS NULL THEN 'Mismatch'
		ELSE 'OK'
	END AS consistency
FROM orders o
LEFT JOIN payments p
ON o.order_id=p.order_id;

-- Order return reason class (synthetic via status)
-- Create return_class on orders: 
-- if status='Returned' and channel IN ('Web','Mobile App') → 'Online Return'; 
-- if status='Returned' and channel='In-Store' → 'Store Return'; 
-- else 'No Return'. 
-- Return order_id, return_class.

SELECT order_id,
	CASE 
	 WHEN status='Returned' AND channel IN ('Web','Mobile App') THEN 'Online Return'
	 WHEN status='Returned' AND channel='In-Store' THEN 'Store Return'
	 ELSE 'No Return'
	END AS return_class
FROM orders;


-- Product portfolio type per supplier
-- For each supplier joined to products, define portfolio_type: 
-- if supplier has products across >=3 categories → 'Broad', 
-- if exactly 2 → 'Medium', if 1 → 'Niche'. 
-- Output one row per supplier: supplier_id, portfolio_type.
-- (Hint: build category count per supplier using a join; you can still implement with a subquery join and CASE WHEN.)


SELECT s.supplier_id,
	CASE
		WHEN cat_count>=3 THEN 'Broad'
		WHEN cat_count=2 THEN 'Medium'
		ELSE 'Niche'
	END AS portfolio_type
FROM suppliers s
JOIN 
(
	SELECT p.supplier_id, COUNT(DISTINCT category_id) AS cat_count
	FROM products p
	GROUP BY p.supplier_id
) pc
ON s.supplier_id=pc.supplier_id;


-- Customer sentiment label
-- Join reviews→customers. 
-- Label sentiment per review: rating >=4 'Positive', rating=3 'Neutral', <3 'Negative'. 
-- Return review_id, customer_id, sentiment.

SELECT *
FROM reviews;

SELECT *
FROM customers;

SELECT r.review_id,r.customer_id,
	CASE
		WHEN r.rating>=4 THEN 'Positive'
		WHEN r.rating=3 THEN 'Neutral'
		ELSE 'Negative'
	END AS sentiment
FROM reviews r
LEFT JOIN customers c
ON r.customer_id=c.customer_id;








