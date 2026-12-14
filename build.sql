drop database if exists ozone_simple;
create database if not exists ozone_simple
  character set utf8mb4
  collate utf8mb4_unicode_ci;

use ozone_simple;

create table users (
    id int auto_increment primary key,
    full_name varchar(120) not null,
    email varchar(120) not null unique,
    city varchar(80) not null default 'Москва',
    created_at timestamp default current_timestamp
);

create table products (
    id int auto_increment primary key,
    title varchar(200) not null,
    category varchar(80) not null,
    price decimal(10, 2) not null check (price > 0),
    stock int not null default 0 check (stock >= 0)
);

create table orders (
    id int auto_increment primary key,
    user_id int not null,
    pickup_point varchar(200) not null,
    status varchar(30) not null default 'created',
    created_at timestamp default current_timestamp,
    delivered_at timestamp null,
    foreign key (user_id) references users(id) on delete restrict
);

create table order_items (
    id int auto_increment primary key,
    order_id int not null,
    product_id int not null,
    quantity int not null default 1 check (quantity > 0),
    price_at_purchase decimal(10, 2) not null check (price_at_purchase > 0),
    foreign key (order_id) references orders(id) on delete cascade,
    foreign key (product_id) references products(id) on delete restrict
);

insert into users (full_name, email, city) values
('Анна Смирнова', 'anna.smirnova@mail.ru', 'Москва'),
('Иван Петров', 'ivan.petrov@yandex.ru', 'Казань'),
('Елена Соколова', 'elena.sok@gmail.com', 'Санкт-Петербург'),
('Дмитрий Волков', 'd.volkov@mail.ru', 'Краснодар'),
('Ольга Морозова', 'morozova.o@yandex.ru', 'Екатеринбург'),
('Сергей Новиков', 's.novikov@gmail.com', 'Новосибирск');

insert into products (title, category, price, stock) values
('Беспроводные наушники SoundPro', 'Электроника', 3490.00, 15),
('Термос металлический 1 л', 'Дом и кухня', 1290.00, 30),
('Крем для рук увлажняющий 75 мл', 'Красота', 420.00, 50),
('Рюкзак городской 20 л', 'Одежда и аксессуары', 2850.00, 12),
('Клавиатура механическая RGB', 'Электроника', 5400.00, 8),
('Набор контейнеров для еды 4 шт', 'Дом и кухня', 890.00, 25);

insert into orders (user_id, pickup_point, status, created_at, delivered_at) values
(1, 'Москва, ул. Ленина, 10', 'delivered', '2026-11-10 14:20:00', '2026-11-12 18:05:00'),
(2, 'Казань, пр. Победы, 45', 'delivered', '2026-11-12 09:15:00', '2026-11-15 12:30:00'),
(3, 'СПб, Невский пр., 88', 'paid', '2026-12-01 16:40:00', null),
(1, 'Москва, ул. Ленина, 10', 'new', '2026-12-05 11:00:00', null),
(4, 'Краснодар, ул. Красная, 120', 'delivered', '2026-11-20 19:10:00', '2026-11-23 15:00:00'),
(5, 'Екатеринбург, ул. Малышева, 5', 'cancelled', '2026-11-25 10:05:00', null),
(6, 'Новосибирск, Красный пр., 30', 'paid', '2026-12-06 13:50:00', null);

insert into order_items (order_id, product_id, quantity, price_at_purchase) values
(1, 1, 1, 3490.00),
(1, 3, 2, 420.00),
(2, 2, 1, 1290.00),
(2, 4, 1, 2850.00),
(3, 1, 1, 3490.00),
(4, 4, 1, 2850.00),
(4, 3, 3, 420.00),
(3, 5, 1, 5400.00),
(5, 1, 2, 3490.00),
(5, 2, 1, 1290.00),
(6, 5, 1, 5400.00),
(7, 4, 1, 2850.00),
(7, 6, 2, 890.00),
(1, 6, 1, 890.00),
(2, 3, 1, 420.00),
(5, 4, 1, 2850.00);

create table order_items_backup like order_items;
insert into order_items_backup select * from order_items;

select 'users' as tbl, count(*) as cnt from users
union all
select 'products', count(*) from products
union all
select 'orders', count(*) from orders
union all
select 'order_items', count(*) from order_items
union all
select 'order_items_backup', count(*) from order_items_backup;
