CREATE DATABASE IF NOT EXISTS rozetka_db CHARACTER SET utf8mb4;
USE rozetka_lab4;

INSERT INTO category (name) VALUES ('Смартфони'), ('Ноутбуки'), ('Навушники');

INSERT INTO product (name, price, stock, category_id) VALUES
 ('Samsung Galaxy S24', 32999.00, 15, 1),
 ('iPhone 15', 39999.00, 10, 1),
 ('Lenovo IdeaPad 3', 24999.00, 7, 2),
 ('ASUS Vivobook 15', 27999.00, 5, 2),
 ('Sony WH-1000XM5', 12999.00, 20, 3),
 ('JBL Tune 510BT', 1799.00, 50, 3);

INSERT INTO customer (first_name, last_name, email, city) VALUES
 ('Іван', 'Петренко', 'ivan@example.com', 'Львів'),
 ('Олена', 'Коваль', 'olena@example.com', 'Київ'),
 ('Андрій', 'Шевченко', 'andriy@example.com', 'Одеса');

INSERT INTO orders (customer_id, status, created_at) VALUES
 (1, 'new', NOW()), (1, 'paid', NOW()), (2, 'shipped', NOW()), (3, 'new', NOW());

INSERT INTO order_item (order_id, product_id, quantity) VALUES
 (1, 1, 1), (1, 6, 2),
 (2, 3, 1),
 (3, 2, 1), (3, 5, 1),
 (4, 6, 3), (4, 1, 1);
