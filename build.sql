DROP DATABASE IF EXISTS ozone_simple;
CREATE DATABASE IF NOT EXISTS ozone_simple
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE ozone_simple;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    city VARCHAR(80),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    category VARCHAR(80) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    pickup_point VARCHAR(200),
    status VARCHAR(30) NOT NULL DEFAULT 'created',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    delivered_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT
);

CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price_at_purchase DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
);

INSERT INTO users (full_name, email, city) VALUES
('Анна Смирнова', 'anna.smirnova@mail.ru', 'Москва'),
('Иван Петров', 'ivan.petrov@yandex.ru', 'Казань'),
('Елена Соколова', 'elena.sok@gmail.com', 'Санкт-Петербург'),
('Дмитрий Волков', 'd.volkov@mail.ru', 'Краснодар');

INSERT INTO products (title, category, price, stock) VALUES
('Беспроводные наушники SoundPro', 'Электроника', 3490.00, 15),
('Термос металлический 1 л', 'Дом и кухня', 1290.00, 30),
('Крем для рук увлажняющий 75 мл', 'Красота', 420.00, 50),
('Рюкзак городской 20 л', 'Одежда и аксессуары', 2850.00, 12);

INSERT INTO orders (user_id, pickup_point, status, created_at, delivered_at) VALUES
(1, 'Москва, ул. Ленина, 10', 'delivered', '2026-11-10 14:20:00', '2026-11-12 18:05:00'),
(2, 'Казань, пр. Победы, 45', 'delivered', '2026-11-12 09:15:00', '2026-11-15 12:30:00'),
(3, 'СПб, Невский пр., 88', 'paid', '2026-12-01 16:40:00', NULL),
(1, 'Москва, ул. Ленина, 10', 'new', '2026-12-05 11:00:00', NULL);

INSERT INTO order_items (order_id, product_id, quantity, price_at_purchase) VALUES
(1, 1, 1, 3490.00),
(1, 3, 2, 420.00),
(2, 2, 1, 1290.00),
(2, 4, 1, 2850.00),
(3, 1, 1, 3490.00),
(4, 4, 1, 2850.00),
(4, 3, 3, 420.00);

CREATE TABLE order_items_backup LIKE order_items;
INSERT INTO order_items_backup SELECT * FROM order_items;

SELECT 'users' AS tbl, COUNT(*) AS cnt FROM users
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_items_backup', COUNT(*) FROM order_items_backup;
