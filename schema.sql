-- WARNING: deletes and rebuilds the ecommerce database
DROP DATABASE IF EXISTS ecommerce;
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;
CREATE TABLE customers (customer_id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL, email VARCHAR(100) NOT NULL UNIQUE, city VARCHAR(50), signup_date DATE NOT NULL);
CREATE TABLE categories (category_id INT AUTO_INCREMENT PRIMARY KEY, category_name VARCHAR(50) NOT NULL UNIQUE);
CREATE TABLE products (product_id INT AUTO_INCREMENT PRIMARY KEY, category_id INT NOT NULL, name VARCHAR(100) NOT NULL, price DECIMAL(10,2) NOT NULL CHECK (price > 0), FOREIGN KEY (category_id) REFERENCES categories(category_id));
CREATE TABLE orders (order_id INT AUTO_INCREMENT PRIMARY KEY, customer_id INT NOT NULL, order_date DATETIME NOT NULL, status ENUM('placed','shipped','delivered','cancelled') NOT NULL DEFAULT 'placed', FOREIGN KEY (customer_id) REFERENCES customers(customer_id));
CREATE TABLE order_items (order_item_id INT AUTO_INCREMENT PRIMARY KEY, order_id INT NOT NULL, product_id INT NOT NULL, quantity INT NOT NULL CHECK (quantity > 0), unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price > 0), FOREIGN KEY (order_id) REFERENCES orders(order_id), FOREIGN KEY (product_id) REFERENCES products(product_id));
CREATE TABLE payments (payment_id INT AUTO_INCREMENT PRIMARY KEY, order_id INT NOT NULL, amount DECIMAL(10,2) NOT NULL CHECK (amount > 0), method ENUM('upi','card','cod','netbanking') NOT NULL, status ENUM('pending','success','failed') NOT NULL, paid_at DATETIME, FOREIGN KEY (order_id) REFERENCES orders(order_id));
CREATE TABLE returns (return_id INT AUTO_INCREMENT PRIMARY KEY, order_item_id INT NOT NULL, quantity INT NOT NULL CHECK (quantity > 0), reason VARCHAR(200), return_date DATE NOT NULL, FOREIGN KEY (order_item_id) REFERENCES order_items(order_item_id));
SHOW TABLES;
