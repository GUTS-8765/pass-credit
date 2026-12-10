SET NAMES utf8mb4;
USE ozon;

-- Чистим демо-заказ, если запускаем повторно
DELETE FROM payments    WHERE order_id = 100;
DELETE FROM order_items WHERE order_id = 100;
DELETE FROM orders      WHERE order_id = 100;

-- ============================================================
-- ЩИТ ОГРАНИЧЕНИЙ — каждая строка должна упасть!
-- ============================================================

-- NOT NULL
INSERT INTO customers (full_name, phone, city)
VALUES (NULL, '+79990000001', 'Москва');
-- ERROR 1048 (23000): Column 'full_name' cannot be null

-- UNIQUE
INSERT INTO customers (full_name, phone, city)
VALUES ('Тест', '+79000000001', 'Москва');
-- ERROR 1062 (23000): Duplicate entry '+79000000001' for key 'customers.phone'

-- CHECK (несуществующая категория)
INSERT INTO products (seller_id, title, category, price, stock)
VALUES (1, 'Тестовый товар', 'Еда', 100, 1);
-- ERROR 3819 (HY000): Check constraint 'chk_products_category' is violated.

-- FOREIGN KEY
INSERT INTO orders (customer_id, order_date, status, total_amount)
VALUES (999, '2026-11-20', 'new', 0);
-- ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails

-- DEFAULT подставляет CURRENT_TIMESTAMP
INSERT INTO customers (full_name, phone, city)
VALUES ('Тест Дефолт', '+79990000002', 'Казань');
SELECT created_at FROM customers WHERE phone = '+79990000002';
-- created_at заполнился автоматически
DELETE FROM customers WHERE phone = '+79990000002';

-- ============================================================
-- ТРАНЗАКЦИЯ: заказ + позиция + платёж
-- ============================================================

SELECT COUNT(*) AS orders_before FROM orders;
-- 15

START TRANSACTION;
    INSERT INTO orders (order_id, customer_id, order_date, status, total_amount)
    VALUES (100, 8, '2026-11-20', 'paid', 1190);

    INSERT INTO order_items (order_id, product_id, quantity, unit_price)
    VALUES (100, 12, 1, 1190);

    INSERT INTO payments (order_id, amount, method, paid_at, status)
    VALUES (100, 1190, 'card', '2026-11-20', 'paid');
COMMIT;

SELECT COUNT(*) AS orders_after_commit FROM orders;


SELECT stock AS stock_before FROM products WHERE product_id = 1;
SELECT COUNT(*) AS payments_before FROM payments;

START TRANSACTION;
    UPDATE products SET stock = stock - 1 WHERE product_id = 1;

    INSERT INTO payments (order_id, amount, method, status)
    VALUES (9999, 1000, 'card', 'pending');
    -- ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails
ROLLBACK;

SELECT stock AS stock_after FROM products WHERE product_id = 1;
SELECT COUNT(*) AS payments_after FROM payments;

SET SESSION TRANSACTION READ ONLY;

SELECT COUNT(*) AS read_ok FROM orders;
-- Чтение проходит.

INSERT INTO customers (full_name, phone, city)
VALUES ('Гость', '+79990000003', 'Москва');
-- ERROR 1792 (25006): Cannot execute statement in a READ ONLY transaction.

SET SESSION TRANSACTION READ WRITE;

-- ============================================================
-- БЕЗОПАСНЫЙ ВИД
-- ============================================================

SELECT * FROM v_safe_orders LIMIT 3;
-- Телефона и email в выводе нет.

SELECT phone FROM v_safe_orders;
-- ERROR 1054 (42S22): Unknown column 'phone' in 'field list'

-- ============================================================
-- ОГРАНИЧЕННЫЙ ВХОД: гость с правом SELECT
-- Требует admin-привилегий (root). Тестируется в ОТДЕЛЬНОМ соединении.
-- ============================================================

CREATE USER IF NOT EXISTS 'ozon_guest'@'localhost' IDENTIFIED BY 'guest_pass';
GRANT SELECT ON ozon.v_safe_orders TO 'ozon_guest'@'localhost';
GRANT SELECT ON ozon.orders        TO 'ozon_guest'@'localhost';
GRANT SELECT ON ozon.customers     TO 'ozon_guest'@'localhost';
GRANT SELECT ON ozon.products      TO 'ozon_guest'@'localhost';
FLUSH PRIVILEGES;



-- Уборка: отзываем и удаляем гостя
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'ozon_guest'@'localhost';
DROP USER IF EXISTS 'ozon_guest'@'localhost';
FLUSH PRIVILEGES;

-- Убираем демо-заказ
DELETE FROM payments    WHERE order_id = 100;
DELETE FROM order_items WHERE order_id = 100;
DELETE FROM orders      WHERE order_id = 100;
