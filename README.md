# rpo25-1-db-final-ozon

Проект по ОП.08 «Основы проектирования баз данных».  
Предметная область — маркетплейс Ozon.

## Область

Клиент оформляет заказ на маркетплейсе. Заказ состоит из позиций товаров, у каждого
товара есть продавец. Платёж связан с заказом. В деньгах считаем сумму заказа и
выручку по товарам, в датах — дату заказа и дату доставки.

## Требования

- **MySQL 8.0.16+** (нужна именно эта версия — `CHECK` в более старых версиях не
  enforced, и щит ограничений перестанет стрелять).
- Кодировка: `utf8mb4`.

## Таблицы

- `customers` — клиенты.
- `sellers` — продавцы.
- `products` — товары.
- `orders` — заказы.
- `order_items` — позиции заказа.
- `payments` — платежи.
- `orders_backup` — резервная копия `orders` через `INSERT … SELECT`.

## Как запустить (Linux / macOS)

```bash
mysql -u root -p --default-character-set=utf8mb4 < build.sql
mysql -u root -p --default-character-set=utf8mb4 ozon    < queries.sql
mysql -u root -p --default-character-set=utf8mb4 ozon    < defense.sql
