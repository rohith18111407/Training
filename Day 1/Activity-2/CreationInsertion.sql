CREATE TABLE suppliers
(
	supplier_id INT CONSTRAINT 	suppliers_pk PRIMARY KEY,
	supplier_name TEXT,
	city TEXT,
	rating NUMERIC
);


CREATE TABLE categories
(
	category_id INT CONSTRAINT categories_pk PRIMARY KEY,
	category_name TEXT
);


CREATE TABLE customers
(
	customer_id INT CONSTRAINT customers_pk PRIMARY KEY,
	customer_name TEXT,
	email VARCHAR(320),
	city TEXT,
	state VARCHAR(4),
	country VARCHAR(30),
	signup_date DATE
);


CREATE TABLE orders
(
	order_id INT CONSTRAINT orders_pk PRIMARY KEY,
	customer_id INT,
	order_date TIMESTAMP,
	channel TEXT,
	status TEXT,
	CONSTRAINT orders_fk1 FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);



CREATE TABLE reviews
(
	review_id INT CONSTRAINT reviews_pk PRIMARY KEY,
	order_id INT,
	customer_id INT,
	rating INT,
	review_date TIMESTAMP,
	comments TEXT,
	CONSTRAINT reviews_fk1 FOREIGN KEY (order_id)
    REFERENCES orders(order_id),
	CONSTRAINT reviews_fk2 FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);

CREATE TABLE products
(
	product_id INT CONSTRAINT products_pk PRIMARY KEY,
	product_name TEXT,
	category_id INT,
	supplier_id INT,
	price NUMERIC,
	cost NUMERIC,
	CONSTRAINT products_fk1 FOREIGN KEY (category_id)
    REFERENCES categories(category_id),
	CONSTRAINT products_fk2 FOREIGN KEY (supplier_id)
    REFERENCES suppliers(supplier_id)
);

CREATE TABLE order_items
(
	order_item_id INT CONSTRAINT order_items_pk PRIMARY KEY,
	order_id INT,
	product_id INT,
	quantity INT,
	unit_price NUMERIC,
	discount NUMERIC,
	CONSTRAINT order_items_fk1 FOREIGN KEY (order_id)
    REFERENCES orders(order_id),
	CONSTRAINT order_items_fk2 FOREIGN KEY (product_id)
    REFERENCES products(product_id)
);




CREATE TABLE payments
(
	order_id INT,
	order_date TIMESTAMP,
	payment_method TEXT,
	payment_date TIMESTAMP,
	CONSTRAINT payments_pk PRIMARY KEY(order_id,order_date),
	CONSTRAINT payments_fk1 FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
);




CREATE TABLE shipments
(
	order_id INT,
	shipped_date TIMESTAMP,
	delivery_date TIMESTAMP,
	shipper TEXT,
	shipping_cost NUMERIC,
	origin_city TEXT,
	destination_city TEXT,
	CONSTRAINT shipments_pk PRIMARY KEY(order_id,shipped_date),
	CONSTRAINT shipments_fk1 FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
);

select *
FROM suppliers;
