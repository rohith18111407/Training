 
CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  name        TEXT NOT NULL,
  city        TEXT
);
 
 
CREATE TABLE orders (
  order_id    INT PRIMARY KEY,
  customer_id INT,             
  order_date  DATE,
  amount      NUMERIC(10,2),
  status      TEXT             
);
 
INSERT INTO customers (customer_id, name, city) VALUES
  (1, 'Alice',   'Bengaluru'),
  (2, 'Bob',     'Chennai'),
  (3, 'Charlie', 'Mumbai'),
  (4, 'Divya',   'Bengaluru'),
  (5, 'Ethan',   'Delhi'); 
 
 
INSERT INTO orders (order_id, customer_id, order_date, amount, status) VALUES
  (101, 1,  '2025-08-01',  750.00, 'paid'),
  (102, 1,  '2025-08-05', 1200.00,  'paid'),
  (103, 2,  '2025-08-02',  300.00, 'paid'),
  (104, 2,  '2025-08-09',  450.00, 'pending'),
  (105, 3,  '2025-08-03', 2000.00,  'paid'),
  (106, 3,  '2025-08-12',  900.00, 'cancelled'),
  (107, 3,  '2025-08-14',  600.00, 'paid'),
  (108, 4,  '2025-08-10',  850.00, 'paid'),
  (109, 4,  '2025-08-15',  400.00, 'pending'),
  (110, 4,  '2025-08-16', 1300.00,  'paid'),
  (111, 42, '2025-08-07',  999.00,  'paid'), 
  (112, 2,  '2025-08-17',  700.00,  'paid');



 SELECT *
 FROM customers;

 SELECT *
 FROM orders;


 
 