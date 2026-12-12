USE ozone_simple;

start transaction;
insert into order_items (order_id, product_id, quantity, price_at_purchase) values (4, 2, 1, 1290.00);
update products set stock = stock - 1 where id = 2;
commit;

select stock from products where id = 5;

start transaction;
insert into order_items (order_id, product_id, quantity, price_at_purchase) values (4, 5, 100, 5400.00);
rollback;

select stock from products where id = 5;

create or replace view v_public_users as
select id, full_name, city from users;

drop user if exists 'ozone_guest'@'localhost';
create user 'ozon_guest'@'localhost' identified by 'GuestPass123!';
GRANT SELECT ON ozone_simple.v_public_users TO 'ozon_guest'@'localhost';
flush privileges;

revoke all privileges, grant option from 'ozone_guest'@'localhost';
drop user if exists 'ozone_guest'@'localhost';
