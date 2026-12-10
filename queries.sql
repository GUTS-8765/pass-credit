SET NAMES utf8mb4;
USE ozon;

-- 1. JOIN двух таблиц: доставленные заказы и клиенты
SELECT o.order_id, c.full_name, o.status, o.total_amount
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = 'delivered'
ORDER BY o.order_id;
-- Ожидаемо: order_id 1,3,7,10,12,14.

-- 2. Цепочка из четырёх таблиц: клиент → заказ → позиция → товар
SELECT c.full_name, o.order_id, p.title, oi.quantity, oi.unit_price
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products p     ON p.product_id  = oi.product_id
WHERE c.customer_id = 1
ORDER BY o.order_id, p.title;
-- Ожидаемо: Анна Смирнова, заказы 1 и 7.

-- 3. GROUP BY + агрегат: выручка по категориям
SELECT p.category,
       SUM(oi.quantity)                 AS qty,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC;
-- Ожидаемо: Электроника — максимальная выручка.

-- 4. GROUP BY + HAVING: клиенты с 2+ заказами
SELECT c.customer_id, c.full_name,
       COUNT(o.order_id)      AS orders_count,
       SUM(o.total_amount)    AS total_spent
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) >= 2
ORDER BY total_spent DESC;
-- HAVING фильтрует уже сгруппированные строки; WHERE — до группировки.

-- 5. Сортировка по двум колонкам
SELECT product_id, title, category, price
FROM products
ORDER BY category ASC, price DESC;

-- 6. Поиск по части текста LIKE
SELECT product_id, title
FROM products
WHERE title LIKE '%Книга%';
-- Ожидаемо: id 9 и 10.

-- 7. CTE: топ-3 товара по выручке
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

-- 8. Виды-меню и вид-форма
SELECT * FROM v_order_summary   ORDER BY order_id    LIMIT 5;
SELECT * FROM v_product_sales   ORDER BY revenue DESC LIMIT 5;
SELECT * FROM v_customer_orders ORDER BY total_spent DESC LIMIT 5;
SELECT * FROM v_order_form      ORDER BY order_id    LIMIT 5;

-- 9. Индекс: план ДО и ПОСЛЕ
-- ВНИМАНИЕ: демо рассчитано на первый запуск после build.sql.
-- Если индекс уже был удалён ранее — пропустите этот DROP.
DROP INDEX idx_orders_customer_status_date ON orders;

EXPLAIN
SELECT * FROM orders
WHERE customer_id = 1 AND status = 'delivered'
ORDER BY order_date DESC;
-- Без индекса: type = ALL, key = NULL (полный скан).

CREATE INDEX idx_orders_customer_status_date
    ON orders (customer_id, status, order_date);

-- Естественный план (при 15 строках MySQL может всё ещё предпочесть ALL)
EXPLAIN
SELECT * FROM orders
WHERE customer_id = 1 AND status = 'delivered'
ORDER BY order_date DESC;

-- Гарантированная демонстрация: FORCE INDEX
EXPLAIN
SELECT * FROM orders FORCE INDEX (idx_orders_customer_status_date)
WHERE customer_id = 1 AND status = 'delivered'
ORDER BY order_date DESC;
-- С FORCE INDEX: key = idx_orders_customer_status_date, type = ref.
-- В реальной БД с тысячами заказов MySQL выберет индекс автоматически.

-- 10. Массовый UPDATE по правилу двух шагов
-- Шаг 1: SELECT с тем же WHERE
SELECT order_id, status, order_date
FROM orders
WHERE status = 'paid' AND order_date < '2026-11-10';
-- Ожидаемо: 2 и 9.

-- Шаг 2: сам UPDATE
UPDATE orders
SET status = 'assembled'
WHERE status = 'paid' AND order_date < '2026-11-10';

-- 11. Массовый DELETE по правилу двух шагов + откат
SELECT payment_id, order_id, status
FROM payments
WHERE status = 'pending';
-- Ожидаемо: 5, 11, 15.

START TRANSACTION;
    DELETE FROM payments WHERE status = 'pending';
    SELECT COUNT(*) AS pending_after_delete FROM payments WHERE status = 'pending';
    -- 0
ROLLBACK;

SELECT COUNT(*) AS pending_after_rollback FROM payments WHERE status = 'pending';
-- 3 — откат вернул данные.
