USE ozone_simple;

SELECT u.full_name, o.id AS order_id, p.title, oi.quantity, oi.price_at_purchase
FROM users u
JOIN orders o ON u.id = o.user_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
ORDER BY u.full_name ASC, o.id DESC;

SELECT id, title, category, price
FROM products
WHERE title LIKE '%1 л%' OR title LIKE '%pro%';

SELECT u.full_name, COUNT(o.id) AS total_orders
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.full_name;

SELECT p.category, SUM(oi.quantity * oi.price_at_purchase) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.id
JOIN orders o ON oi.order_id = o.id
WHERE o.status != 'cancelled'
GROUP BY p.category
HAVING revenue > 5000;

WITH avg_price_cte AS (
    SELECT AVG(price) AS avg_val FROM products
)
SELECT title, price
FROM products, avg_price_cte
WHERE products.price > avg_price_cte.avg_val;

CREATE OR REPLACE VIEW v_active_orders AS
SELECT id, user_id, pickup_point, status FROM orders WHERE status IN ('new', 'paid');

CREATE OR REPLACE VIEW v_low_stock AS
SELECT id, title, stock FROM products WHERE stock < 15;

CREATE OR REPLACE VIEW v_delivered_orders AS
SELECT id, user_id, delivered_at FROM orders WHERE status = 'delivered';

CREATE OR REPLACE VIEW v_order_receipts AS
SELECT 
    o.id AS 'Номер заказа',
    u.full_name AS 'Покупатель',
    DATE_FORMAT(o.created_at, '%d.%m.%Y %H:%i') AS 'Дата оформления',
    CONCAT(ROUND(SUM(oi.quantity * oi.price_at_purchase), 0), ' руб.') AS 'Итого'
FROM orders o
JOIN users u ON o.user_id = u.id
JOIN order_items oi ON o.id = oi.order_id
GROUP BY o.id, u.full_name, o.created_at;

SELECT * FROM v_order_receipts;

EXPLAIN SELECT * FROM orders WHERE status = 'paid';
CREATE INDEX idx_orders_status ON orders(status);
EXPLAIN SELECT * FROM orders WHERE status = 'paid';

SELECT id, title, price FROM products WHERE category = 'Красота';
UPDATE products SET price = ROUND(price * 1.10, 2) WHERE category = 'Красота';
set sql_safe_updates = 0;
update products set price  =  round(price * 1.10, 2) where category = 'Красота';
set sql_safe_updates = 1;
