-- Customers
CREATE TABLE customers (
  customer_id   SERIAL PRIMARY KEY,
  full_name     TEXT NOT NULL,
  email         TEXT UNIQUE NOT NULL,
  city          TEXT NOT NULL
);
 
-- Departments & Employees 
CREATE TABLE departments (
  department_id SERIAL PRIMARY KEY,
  department_name TEXT NOT NULL
);
 
CREATE TABLE employees (
  employee_id   SERIAL PRIMARY KEY,
  full_name     TEXT NOT NULL,
  department_id INT REFERENCES departments(department_id),
  city          TEXT
);
 
-- Suppliers & Categories
CREATE TABLE suppliers (
  supplier_id SERIAL PRIMARY KEY,
  supplier_name TEXT NOT NULL,
  city          TEXT NOT NULL
);
 
CREATE TABLE categories (
  category_id SERIAL PRIMARY KEY,
  category_name TEXT NOT NULL
);
 
-- Products
CREATE TABLE products (
  product_id  SERIAL PRIMARY KEY,
  sku         TEXT UNIQUE NOT NULL,
  product_name TEXT NOT NULL,
  category_id INT REFERENCES categories(category_id),
  supplier_id INT REFERENCES suppliers(supplier_id),
  price       NUMERIC(10,2) NOT NULL
);
 
-- Orders & Order Items
CREATE TABLE orders (
  order_id     SERIAL PRIMARY KEY,
  customer_id  INT REFERENCES customers(customer_id),
  order_date   DATE NOT NULL,
  status       TEXT NOT NULL  -- placed | shipped | delivered | cancelled
);
 
CREATE TABLE order_items (
  order_item_id SERIAL PRIMARY KEY,
  order_id     INT REFERENCES orders(order_id),
  product_id   INT REFERENCES products(product_id),
  quantity     INT NOT NULL,
  unit_price   NUMERIC(10,2) NOT NULL
);
 
-- Payments & Shipments
CREATE TABLE payments (
  payment_id  SERIAL PRIMARY KEY,
  order_id    INT REFERENCES orders(order_id),
  amount      NUMERIC(10,2) NOT NULL,
  paid_on     DATE NOT NULL,
  method      TEXT NOT NULL  -- card | upi | cash
);
 
CREATE TABLE shipments (
  shipment_id SERIAL PRIMARY KEY,
  order_id    INT REFERENCES orders(order_id),
  shipped_on  DATE,
  carrier     TEXT,
  tracking_no TEXT
);


-- Customers
INSERT INTO customers (full_name, email, city) VALUES
('Aanya Nair','aanya@retailx.com','Bengaluru'),
('Bharat Iyer','bharat@retailx.com','Mumbai'),
('Charu Rao','charu@retailx.com','Chennai'),
('Dev Khanna','dev@retailx.com','Pune'),
('Esha Pillai','esha@retailx.com','Hyderabad'),
('Farhan Ali','farhan@retailx.com','Delhi'),
('Gia Mehta','gia@retailx.com','Bengaluru'),
('Harsh Gupta','harsh@retailx.com','Kolkata');
 
-- Departments & Employees
INSERT INTO departments (department_name) VALUES
('Sales'),('Support'),('Logistics'),('Procurement'),('Finance');
 
INSERT INTO employees (full_name, department_id, city) VALUES
('Ishaan Verma',1,'Bengaluru'),
('Jia Shah',2,'Mumbai'),
('Kiran Das',3,'Delhi'),
('Leela Reddy',4,'Hyderabad'),
('Mohan Jain',1,'Chennai'),
('Nina Kapoor',5,'Pune');
 
-- Suppliers
INSERT INTO suppliers (supplier_name, city) VALUES
('Alpha Traders','Mumbai'),
('Bright Supplies','Delhi'),
('Crescent Wholesale','Chennai'),
('Delta Distributors','Bengaluru');
 
-- Categories
INSERT INTO categories (category_name) VALUES
('Electronics'),('Home'),('Grocery'),('Sports'),('Books');
 
-- Products
INSERT INTO products (sku, product_name, category_id, supplier_id, price) VALUES
('EL-1001','Bluetooth Speaker',1,1,1999.00),
('EL-1002','Wireless Mouse',1,1,799.00),
('HM-2001','Ceramic Mug',2,4,299.00),
('GR-3001','Organic Honey 500g',3,3,499.00),
('SP-4001','Yoga Mat',4,2,1199.00),
('BK-5001','SQL for Beginners',5,2,899.00),
('EL-1003','USB-C Charger',1,1,999.00),
('HM-2002','LED Lamp',2,4,1299.00),
('SP-4002','Football Size 5',4,2,1599.00),
('GR-3002','Green Tea 100 bags',3,3,349.00);
 
-- Orders
INSERT INTO orders (customer_id, order_date, status) VALUES
(1,'2025-03-01','placed'),
(2,'2025-03-02','delivered'),
(3,'2025-03-05','shipped'),
(1,'2025-03-10','delivered'),
(4,'2025-03-11','placed'),
(5,'2025-03-12','cancelled'),
(6,'2025-03-15','delivered'),
(7,'2025-03-18','shipped'),
(8,'2025-03-20','placed'),
(3,'2025-03-22','delivered');
 
-- Order Items
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1,1,1,1999.00),
(1,3,2,299.00),
(2,2,1,799.00),
(2,6,1,899.00),
(3,5,1,1199.00),
(4,4,2,499.00),
(4,7,1,999.00),
(5,8,1,1299.00),
(6,9,1,1599.00),
(6,10,2,349.00),
(7,1,1,1999.00),
(7,2,2,799.00),
(8,5,1,1199.00),
(8,3,2,299.00),
(9,6,1,899.00),
(9,7,1,999.00),
(10,4,1,499.00),
(10,10,1,349.00),
(3,1,1,1999.00),
(5,2,1,799.00);
 
-- Payments
INSERT INTO payments (order_id, amount, paid_on, method) VALUES
(1,2597.00,'2025-03-01','upi'),
(2,1698.00,'2025-03-02','card'),
(3,3198.00,'2025-03-06','card'),
(4,1997.00,'2025-03-11','card'),
(6,2297.00,'2025-03-15','cash'),
(7,3597.00,'2025-03-16','card'),
(8,1797.00,'2025-03-19','upi'),
(10,848.00,'2025-03-22','card');
 
-- Shipments
INSERT INTO shipments (order_id, shipped_on, carrier, tracking_no) VALUES
(2,'2025-03-02','Bluedart','BDX10002'),
(3,'2025-03-06','Delhivery','DLV10003'),
(4,'2025-03-11','Bluedart','BDX10004'),
(6,'2025-03-15','Ecom','ECM10006'),
(7,'2025-03-16','Delhivery','DLV10007'),
(10,'2025-03-23','Bluedart','BDX10010');