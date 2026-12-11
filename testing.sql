-- Run ONE block at a time. Tests marked "SHOULD FAIL" must show an error.
USE ecommerce;

-- A. ALTER
ALTER TABLE customers ADD phone VARCHAR(15);

-- B. INSERT, UPDATE, DELETE (valid input)
INSERT INTO customers (customer_id, name, email, city, signup_date)
VALUES (1000, 'Test User', 'test@example.com', 'Mumbai', '2026-12-11');
UPDATE customers SET city = 'Pune' WHERE customer_id = 1000;
SELECT * FROM customers WHERE customer_id = 1000;
DELETE FROM customers WHERE customer_id = 1000;

-- C. Subquery: customers who never ordered
SELECT customer_id, name FROM customers
WHERE customer_id NOT IN (SELECT customer_id FROM orders);

-- T1. Duplicate email (SHOULD FAIL)
INSERT INTO customers (name, email, signup_date)
VALUES ('Copy', 'customer1@example.com', '2026-12-11');

-- T2. NULL name (SHOULD FAIL)
INSERT INTO customers (name, email, signup_date)
VALUES (NULL, 'null@example.com', '2026-12-11');

-- T3. Negative price (SHOULD FAIL)
INSERT INTO products (category_id, name, price) VALUES (1, 'Bad Item', -50);

-- T4. Order for a customer who doesn't exist (SHOULD FAIL)
INSERT INTO orders (customer_id, order_date) VALUES (9999, NOW());

-- T5. Zero quantity, edge case (SHOULD FAIL)
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (1, 1, 0, 100);

-- T6. Rollback
START TRANSACTION;
UPDATE products SET price = price * 2 WHERE product_id = 1;
SELECT price FROM products WHERE product_id = 1;   -- 2998.00
ROLLBACK;
SELECT price FROM products WHERE product_id = 1;   -- 1499.00

-- Index: check the plan, add the index, check again
EXPLAIN SELECT * FROM orders
WHERE status = 'delivered' AND order_date >= '2026-11-01';

CREATE INDEX idx_orders_status_date ON orders (status, order_date);

EXPLAIN SELECT * FROM orders
WHERE status = 'delivered' AND order_date >= '2026-11-01';
