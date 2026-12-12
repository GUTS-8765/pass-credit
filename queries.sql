SET NAMES utf8mb4;
USE ozon;


SELECT o.order_id, c.full_name, o.status, o.total_amount
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = 'delivered'
ORDER BY o.order_id;

SELECT c.full_name, o.order_id, p.title, oi.quantity, oi.unit_price
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products p     ON p.product_id  = oi.product_id
WHERE c.customer_id = 1
ORDER BY o.order_id, p.title;

SELECT p.category,
       SUM(oi.quantity)                 AS qty,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;

SELECT c.customer_id, c.full_name,
       COUNT(o.order_id)      AS orders_count,
       SUM(o.total_amount)    AS total_spent
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) >= 2
ORDER BY total_spent DESC;

SELECT product_id, title, category, price
FROM products
ORDER BY category ASC, price DESC;


SELECT product_id, title
FROM products
WHERE title LIKE '%Книга%';

WITH product_revenue AS (
    SELECT p.product_id, p.title,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON oi.product_id = p.product_id
    GROUP BY p.product_id, p.title
)
SELECT *
FROM product_revenue
ORDER BY revenue DESC
LIMIT 3;

SELECT * FROM v_order_summary   ORDER BY order_id    LIMIT 5;
SELECT * FROM v_product_sales   ORDER BY revenue DESC LIMIT 5;
SELECT * FROM v_customer_orders ORDER BY total_spent DESC LIMIT 5;
SELECT * FROM v_order_form      ORDER BY order_id    LIMIT 5;


DROP INDEX idx_orders_customer_status_date ON orders;

EXPLAIN
SELECT * FROM orders
WHERE customer_id = 1 AND status = 'delivered'
ORDER BY order_date DESC;

CREATE INDEX idx_orders_customer_status_date
    ON orders (customer_id, status, order_date);

EXPLAIN
SELECT * FROM orders
WHERE customer_id = 1 AND status = 'delivered'
ORDER BY order_date DESC;

EXPLAIN
SELECT * FROM orders FORCE INDEX (idx_orders_customer_status_date)
WHERE customer_id = 1 AND status = 'delivered'
ORDER BY order_date DESC;

SELECT order_id, status, order_date
FROM orders
WHERE status = 'paid' AND order_date < '2026-11-10';

UPDATE orders
SET status = 'assembled'
WHERE status = 'paid' AND order_date < '2026-11-10';

SELECT payment_id, order_id, status
FROM payments
WHERE status = 'pending';


START TRANSACTION;
    DELETE FROM payments WHERE status = 'pending';
    SELECT COUNT(*) AS pending_after_delete FROM payments WHERE status = 'pending';

ROLLBACK;

SELECT COUNT(*) AS pending_after_rollback FROM payments WHERE status = 'pending';
