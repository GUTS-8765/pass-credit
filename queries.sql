use ozone_simple;

select 
    u.full_name, 
    o.id as order_id, 
    p.title, 
    oi.quantity, 
    oi.price_at_purchase
from users u
join orders o on u.id = o.user_id
join order_items oi on o.id = oi.order_id
join products p on oi.product_id = p.id
order by u.full_name asc, o.id desc;

select id, title, category, price
from products
where title like '%1 л%' or title like '%pro%';

select 
    u.full_name, 
    count(o.id) as total_orders
from users u
left join orders o on u.id = o.user_id
group by u.id, u.full_name;

select 
    p.category, 
    sum(oi.quantity * oi.price_at_purchase) as revenue
from order_items oi
join products p on oi.product_id = p.id
join orders o on oi.order_id = o.id
where o.status != 'cancelled' or o.status is null
group by p.category
having revenue > 5000;

with avg_price_cte as (
    select avg(price) as avg_val from products
)
select p.title, p.price
from products p
cross join avg_price_cte a
where p.price > a.avg_val;

create or replace view v_active_orders as
select id, user_id, pickup_point, status
from orders
where status in ('new', 'paid');

create or replace view v_low_stock as
select id, title, stock
from products
where stock < 15;

create or replace view v_delivered_orders as
select id, user_id, delivered_at
from orders
where status = 'delivered';

create or replace view v_order_receipts as
select 
    o.id as 'Номер заказа',
    u.full_name as 'Покупатель',
    date_format(o.created_at, '%d.%m.%Y %H:%i') as 'Дата оформления',
    concat(round(sum(oi.quantity * oi.price_at_purchase), 2), ' руб.') as 'Итого'
from orders o
join users u on o.user_id = u.id
join order_items oi on o.id = oi.order_id
group by o.id, u.full_name, o.created_at;

select * from v_order_receipts;

set @idx_exists = (
    select count(*) 
    from information_schema.statistics 
    where table_schema = database() 
      and table_name = 'orders' 
      and index_name = 'idx_orders_status'
);
set @drop_sql = if(@idx_exists > 0, 'drop index idx_orders_status on orders', 'select 1');
prepare stmt from @drop_sql;
execute stmt;
deallocate prepare stmt;

explain select * from orders where status = 'paid';

create index idx_orders_status on orders(status);

explain select * from orders where status = 'paid';

select id, title, price from products where category = 'Красота';

set sql_safe_updates = 0;

update products
set price = round(price * 1.10, 2)
where category = 'Красота';

set sql_safe_updates = 1;

select id, title, price from products where category = 'Красота';
