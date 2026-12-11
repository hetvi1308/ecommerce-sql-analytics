USE ecommerce;
-- Revenue = delivered orders only (before returns)

-- 1. Monthly revenue
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS month,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'delivered'
GROUP BY month
ORDER BY month;

-- 2. Top 5 products (window function)
SELECT p.name,
       SUM(oi.quantity) AS units_sold,
       SUM(oi.quantity * oi.unit_price) AS revenue,
       RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS rnk
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'delivered'
GROUP BY p.product_id, p.name
ORDER BY rnk
LIMIT 5;

-- 3. Repeat customers (more than 1 delivered order)
SELECT c.customer_id, c.name, COUNT(*) AS total_orders
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.status = 'delivered'
GROUP BY c.customer_id, c.name
HAVING COUNT(*) > 1
ORDER BY total_orders DESC;

-- 4. Average order value (CTE)
WITH order_totals AS (
  SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS total
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'delivered'
  GROUP BY o.order_id
)
SELECT ROUND(AVG(total), 2) AS avg_order_value
FROM order_totals;

-- 5. Return rate by category
SELECT c.category_name,
       SUM(oi.quantity) AS units_sold,
       COALESCE(SUM(r.quantity), 0) AS units_returned,
       ROUND(100 * COALESCE(SUM(r.quantity), 0) / SUM(oi.quantity), 2) AS return_rate_pct
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
JOIN categories c ON c.category_id = p.category_id
LEFT JOIN returns r ON r.order_item_id = oi.order_item_id
WHERE o.status = 'delivered'
GROUP BY c.category_id, c.category_name
ORDER BY return_rate_pct DESC;
