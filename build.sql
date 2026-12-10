SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS ozon
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE ozon;

-- ---------- Чистка в обратном порядке ----------
DROP VIEW  IF EXISTS v_order_form;
DROP VIEW  IF EXISTS v_safe_orders;
DROP VIEW  IF EXISTS v_customer_orders;
DROP VIEW  IF EXISTS v_product_sales;
DROP VIEW  IF EXISTS v_order_summary;

DROP TABLE IF EXISTS orders_backup;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS sellers;
DROP TABLE IF EXISTS customers;

-- ============================================================
-- СЕКЦИЯ 1. ТАБЛИЦЫ
-- ============================================================

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    phone       VARCHAR(20)  NOT NULL UNIQUE,
    email       VARCHAR(100) UNIQUE,
    city        VARCHAR(50)  NOT NULL,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_customers_city
        CHECK (city IN ('Москва','Санкт-Петербург','Казань','Новосибирск','Екатеринбург'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE sellers (
    seller_id   INT AUTO_INCREMENT PRIMARY KEY,
    seller_name VARCHAR(100) NOT NULL UNIQUE,
    inn         VARCHAR(12)  NOT NULL UNIQUE,
    rating      DECIMAL(3,2) NOT NULL DEFAULT 5.0,
    is_active   TINYINT      NOT NULL DEFAULT 1,
    CONSTRAINT chk_sellers_inn    CHECK (LENGTH(inn) IN (10, 12)),
    CONSTRAINT chk_sellers_rating CHECK (rating BETWEEN 0 AND 5),
    CONSTRAINT chk_sellers_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE products (
    product_id  INT AUTO_INCREMENT PRIMARY KEY,
    seller_id   INT          NOT NULL,
    title       VARCHAR(200) NOT NULL,
    category    VARCHAR(50)  NOT NULL,
    price       INT          NOT NULL,
    stock       INT          NOT NULL DEFAULT 0,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_products_category
        CHECK (category IN ('Электроника','Дом','Красота','Спорт','Книги')),
    CONSTRAINT chk_products_price CHECK (price > 0),
    CONSTRAINT chk_products_stock CHECK (stock >= 0),
    CONSTRAINT fk_products_seller
        FOREIGN KEY (seller_id) REFERENCES sellers(seller_id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE orders (
    order_id     INT AUTO_INCREMENT PRIMARY KEY,
    customer_id  INT          NOT NULL,
    order_date   DATE         NOT NULL DEFAULT (CURDATE()),
    status       VARCHAR(20)  NOT NULL DEFAULT 'new',
    total_amount INT          NOT NULL DEFAULT 0,
    delivered_at DATE         NULL,
    CONSTRAINT chk_orders_status
        CHECK (status IN ('new','paid','assembled','shipped','delivered','cancelled')),
    CONSTRAINT chk_orders_total CHECK (total_amount >= 0),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE order_items (
    item_id    INT AUTO_INCREMENT PRIMARY KEY,
    order_id   INT NOT NULL,
    product_id INT NOT NULL,
    quantity   INT NOT NULL,
    unit_price INT NOT NULL,
    CONSTRAINT chk_items_qty   CHECK (quantity   > 0),
    CONSTRAINT chk_items_price CHECK (unit_price > 0),
    CONSTRAINT uq_items_order_product UNIQUE (order_id, product_id),
    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id)   REFERENCES orders(order_id)     ON DELETE CASCADE,
    CONSTRAINT fk_items_product
        FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id   INT         NOT NULL,
    amount     INT         NOT NULL,
    method     VARCHAR(10) NOT NULL,
    paid_at    DATE        NULL,
    status     VARCHAR(20) NOT NULL DEFAULT 'pending',
    CONSTRAINT chk_payments_amount CHECK (amount > 0),
    CONSTRAINT chk_payments_method CHECK (method IN ('card','sbp','cash')),
    CONSTRAINT chk_payments_status CHECK (status IN ('pending','paid','refunded')),
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE orders_backup (
    order_id     INT PRIMARY KEY,
    customer_id  INT         NOT NULL,
    order_date   DATE        NOT NULL,
    status       VARCHAR(20) NOT NULL,
    total_amount INT         NOT NULL,
    delivered_at DATE        NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- СЕКЦИЯ 2. ДАННЫЕ
-- ============================================================

INSERT INTO customers (customer_id, full_name, phone, email, city, created_at) VALUES
(1, 'Анна Смирнова',    '+79000000001', 'anna@example.ru',    'Москва',          '2026-10-01 10:00:00'),
(2, 'Иван Петров',      '+79000000002', 'ivan@example.ru',    'Санкт-Петербург', '2026-10-02 11:00:00'),
(3, 'Мария Кузнецова',  '+79000000003', NULL,                 'Казань',          '2026-10-03 12:00:00'),
(4, 'Дмитрий Волков',   '+79000000004', 'dmitry@example.ru',  'Новосибирск',     '2026-10-04 13:00:00'),
(5, 'Елена Соколова',   '+79000000005', NULL,                 'Екатеринбург',    '2026-10-05 14:00:00'),
(6, 'Олег Морозов',     '+79000000006', 'oleg@example.ru',    'Москва',          '2026-10-06 15:00:00'),
(7, 'Татьяна Новикова', '+79000000007', 'tatiana@example.ru', 'Санкт-Петербург', '2026-10-07 16:00:00'),
(8, 'Сергей Лебедев',   '+79000000008', NULL,                 'Казань',          '2026-10-08 17:00:00');

INSERT INTO sellers (seller_id, seller_name, inn, rating, is_active) VALUES
(1, 'ТехноМаркет',  '7701234567', 4.80, 1),
(2, 'Домашний Уют', '7802345678', 4.60, 1),
(3, 'Beauty Lab',   '7703456789', 4.90, 1),
(4, 'SportLine',    '7904567890', 4.40, 1),
(5, 'Книжный Дом',  '7705678901', 4.70, 1);

INSERT INTO products (product_id, seller_id, title, category, price, stock, created_at) VALUES
(1,  1, 'Смартфон Ozon Phone X 128 ГБ', 'Электроника', 24990, 25, '2026-10-10 09:00:00'),
(2,  1, 'Наушники AirBuds Pro',          'Электроника',  6990, 40, '2026-10-10 09:10:00'),
(3,  2, 'Кофеварка HomeBar',             'Дом',          8990, 12, '2026-10-11 10:00:00'),
(4,  2, 'Плед шерстяной',                'Дом',          2490, 30, '2026-10-11 10:10:00'),
(5,  3, 'Крем для лица Hydra',           'Красота',      1290, 50, '2026-10-12 11:00:00'),
(6,  3, 'Набор масок для лица',          'Красота',       990, 35, '2026-10-12 11:10:00'),
(7,  4, 'Коврик для йоги',               'Спорт',        1990, 20, '2026-10-13 12:00:00'),
(8,  4, 'Гантели 5 кг пара',             'Спорт',        3490, 15, '2026-10-13 12:10:00'),
(9,  5, 'Книга «SQL для всех»',          'Книги',        1490, 18, '2026-10-14 13:00:00'),
(10, 5, 'Книга «Базы данных: практика»', 'Книги',        1790, 10, '2026-10-14 13:10:00'),
(11, 1, 'Powerbank 20000 mAh',           'Электроника',  2990, 22, '2026-10-15 14:00:00'),
(12, 2, 'Органайзер для кухни',          'Дом',          1190, 28, '2026-10-15 14:10:00');

-- delivered_at = NULL у недоставленных заказов (дата реально неизвестна — не 0 и не '')
INSERT INTO orders (order_id, customer_id, order_date, status, total_amount, delivered_at) VALUES
(1,  1, '2026-11-01', 'delivered', 31980, '2026-11-05'),
(2,  2, '2026-11-02', 'paid',       8990, NULL),
(3,  3, '2026-11-03', 'delivered',   2280, '2026-11-07'),
(4,  4, '2026-11-04', 'shipped',     5480, NULL),
(5,  5, '2026-11-05', 'new',         1490, NULL),
(6,  6, '2026-11-06', 'cancelled',   6990, NULL),
(7,  1, '2026-11-07', 'delivered',   2490, '2026-11-10'),
(8,  7, '2026-11-08', 'assembled',   3480, NULL),
(9,  8, '2026-11-09', 'paid',        9980, NULL),
(10, 2, '2026-11-10', 'delivered',   2990, '2026-11-12'),
(11, 3, '2026-11-11', 'new',         1190, NULL),
(12, 4, '2026-11-12', 'delivered',   3490, '2026-11-15'),
(13, 5, '2026-11-13', 'paid',        1790, NULL),
(14, 6, '2026-11-14', 'delivered',   1290, '2026-11-16'),
(15, 7, '2026-11-15', 'new',         3980, NULL);

INSERT INTO order_items (item_id, order_id, product_id, quantity, unit_price) VALUES
(1,  1,  1, 1, 24990),
(2,  1,  2, 1,  6990),
(3,  2,  3, 1,  8990),
(4,  3,  5, 1,  1290),
(5,  3,  6, 1,   990),
(6,  4,  7, 1,  1990),
(7,  4,  8, 1,  3490),
(8,  5,  9, 1,  1490),
(9,  6,  2, 1,  6990),
(10, 7,  4, 1,  2490),
(11, 8,  4, 1,  2490),
(12, 8,  6, 1,   990),
(13, 9, 11, 1,  2990),
(14, 9,  2, 1,  6990),
(15, 10, 11, 1, 2990),
(16, 11, 12, 1, 1190),
(17, 12, 8,  1, 3490),
(18, 13, 10, 1, 1790),
(19, 14, 5,  1, 1290),
(20, 15, 4,  1, 2490),
(21, 15, 9,  1, 1490);

INSERT INTO payments (payment_id, order_id, amount, method, paid_at, status) VALUES
(1,  1, 31980, 'card', '2026-11-01', 'paid'),
(2,  2,  8990, 'sbp',  '2026-11-02', 'paid'),
(3,  3,  2280, 'card', '2026-11-03', 'paid'),
(4,  4,  5480, 'card', '2026-11-04', 'paid'),
(5,  5,  1490, 'sbp',  NULL,         'pending'),
(6,  6,  6990, 'card', '2026-11-06', 'refunded'),
(7,  7,  2490, 'card', '2026-11-07', 'paid'),
(8,  8,  3480, 'sbp',  '2026-11-08', 'paid'),
(9,  9,  9980, 'card', '2026-11-09', 'paid'),
(10, 10, 2990, 'sbp',  '2026-11-10', 'paid'),
(11, 11, 1190, 'cash', NULL,         'pending'),
(12, 12, 3490, 'card', '2026-11-12', 'paid'),
(13, 13, 1790, 'sbp',  '2026-11-13', 'paid'),
(14, 14, 1290, 'card', '2026-11-14', 'paid'),
(15, 15, 3980, 'sbp',  NULL,         'pending');

-- Резервная копия orders через INSERT ... SELECT
INSERT INTO orders_backup (order_id, customer_id, order_date, status, total_amount, delivered_at)
SELECT order_id, customer_id, order_date, status, total_amount, delivered_at
FROM orders;

-- ============================================================
-- СЕКЦИЯ 3. ПРОВЕРКА ОБЪЁМОВ
-- ============================================================

SELECT 'customers'    AS table_name, COUNT(*) AS rows_count FROM customers
UNION ALL SELECT 'sellers',       COUNT(*) FROM sellers
UNION ALL SELECT 'products',      COUNT(*) FROM products
UNION ALL SELECT 'orders',        COUNT(*) FROM orders
UNION ALL SELECT 'order_items',   COUNT(*) FROM order_items
UNION ALL SELECT 'payments',      COUNT(*) FROM payments
UNION ALL SELECT 'orders_backup', COUNT(*) FROM orders_backup;

-- Ожидаемый вывод: 8, 5, 12, 15, 21, 15, 15

-- ============================================================
-- СЕКЦИЯ 4. ВИДЫ
-- ============================================================

CREATE OR REPLACE VIEW v_order_summary AS
SELECT o.order_id,
       c.full_name AS customer,
       o.order_date,
       o.status,
       o.total_amount,
       (SELECT COALESCE(SUM(oi.quantity), 0)
          FROM order_items oi
         WHERE oi.order_id = o.order_id) AS items_qty
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id;

CREATE OR REPLACE VIEW v_product_sales AS
SELECT p.product_id,
       p.title,
       p.category,
       s.seller_name,
       COALESCE(SUM(oi.quantity), 0)                  AS sold_qty,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0)  AS revenue
FROM products p
JOIN sellers s ON s.seller_id = p.seller_id
LEFT JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.title, p.category, s.seller_name;

CREATE OR REPLACE VIEW v_customer_orders AS
SELECT c.customer_id,
       c.full_name,
       COUNT(o.order_id)               AS orders_count,
       COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name;

-- Безопасный вид: телефона и email нет
CREATE OR REPLACE VIEW v_safe_orders AS
SELECT o.order_id,
       c.full_name,
       c.city,
       o.order_date,
       o.status,
       o.total_amount
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id;

-- Вид-форма: дата и число по-человечески
CREATE OR REPLACE VIEW v_order_form AS
SELECT o.order_id,
       c.full_name AS customer,
       DATE_FORMAT(o.order_date, '%d.%m.%Y') AS order_date_ru,
       ROUND(o.total_amount, 2)              AS total_rub,
       CASE o.status
           WHEN 'new'       THEN 'Новый'
           WHEN 'paid'      THEN 'Оплачен'
           WHEN 'assembled' THEN 'Собран'
           WHEN 'shipped'   THEN 'Отправлен'
           WHEN 'delivered' THEN 'Доставлен'
           WHEN 'cancelled' THEN 'Отменён'
       END AS status_ru
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id;

-- ============================================================
-- СЕКЦИЯ 5. ИНДЕКСЫ
-- ============================================================

-- Уникальный индекс под бизнес-правило: у одного продавца нет двух товаров с одним названием
CREATE UNIQUE INDEX ux_products_seller_title
    ON products (seller_id, title);

-- Обычный индекс под частый запрос: заказы клиента по статусу и дате
CREATE INDEX idx_orders_customer_status_date
    ON orders (customer_id, status, order_date);
