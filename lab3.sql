CREATE DATABASE IF NOT EXISTS rozetka_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE rozetka_db;

DROP TABLE IF EXISTS favorites;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS search_queries;
DROP TABLE IF EXISTS product_images;
DROP TABLE IF EXISTS product_attribute_values;
DROP TABLE IF EXISTS category_attributes;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS attributes;
DROP TABLE IF EXISTS sellers;
DROP TABLE IF EXISTS brands;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    parent_id   INT UNSIGNED NULL,
    name        VARCHAR(100) NOT NULL,
    slug        VARCHAR(120) NOT NULL,
    PRIMARY KEY (category_id),
    UNIQUE KEY uq_categories_slug (slug),
    KEY idx_categories_parent (parent_id),
    CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id)
        REFERENCES categories (category_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE brands (
    brand_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name     VARCHAR(80)  NOT NULL,
    country  VARCHAR(60)  NULL,
    PRIMARY KEY (brand_id),
    UNIQUE KEY uq_brands_name (name)
) ENGINE=InnoDB;

CREATE TABLE sellers (
    seller_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name      VARCHAR(100) NOT NULL,
    rating    DECIMAL(2,1) NOT NULL DEFAULT 5.0,
    PRIMARY KEY (seller_id),
    UNIQUE KEY uq_sellers_name (name)
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    category_id INT UNSIGNED NOT NULL,
    brand_id    INT UNSIGNED NOT NULL,
    seller_id   INT UNSIGNED NOT NULL,
    sku         VARCHAR(30)   NOT NULL,
    name        VARCHAR(200)  NOT NULL,
    description TEXT          NULL,
    price       DECIMAL(10,2) NOT NULL,
    stock_qty   INT UNSIGNED  NOT NULL DEFAULT 0,
    is_active   TINYINT(1)    NOT NULL DEFAULT 1,
    created_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (product_id),
    UNIQUE KEY uq_products_sku (sku),
    KEY idx_products_category_price (category_id, price),
    KEY idx_products_brand (brand_id),
    KEY idx_products_seller (seller_id),
    KEY idx_products_active_price (is_active, price),
    FULLTEXT KEY ft_products_search (name, description),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories (category_id),
    CONSTRAINT fk_products_brand    FOREIGN KEY (brand_id)    REFERENCES brands (brand_id),
    CONSTRAINT fk_products_seller   FOREIGN KEY (seller_id)   REFERENCES sellers (seller_id),
    CONSTRAINT chk_products_price   CHECK (price >= 0)
) ENGINE=InnoDB;

CREATE TABLE attributes (
    attribute_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name         VARCHAR(100) NOT NULL,
    unit         VARCHAR(20)  NULL,
    PRIMARY KEY (attribute_id),
    UNIQUE KEY uq_attributes_name (name)
) ENGINE=InnoDB;

CREATE TABLE category_attributes (
    category_id   INT UNSIGNED NOT NULL,
    attribute_id  INT UNSIGNED NOT NULL,
    is_filterable TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (category_id, attribute_id),
    CONSTRAINT fk_ca_category  FOREIGN KEY (category_id)  REFERENCES categories (category_id) ON DELETE CASCADE,
    CONSTRAINT fk_ca_attribute FOREIGN KEY (attribute_id) REFERENCES attributes (attribute_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE product_attribute_values (
    product_id   INT UNSIGNED NOT NULL,
    attribute_id INT UNSIGNED NOT NULL,
    value        VARCHAR(255) NOT NULL,
    PRIMARY KEY (product_id, attribute_id),
    KEY idx_pav_attr_value (attribute_id, value),
    CONSTRAINT fk_pav_product   FOREIGN KEY (product_id)   REFERENCES products (product_id) ON DELETE CASCADE,
    CONSTRAINT fk_pav_attribute FOREIGN KEY (attribute_id) REFERENCES attributes (attribute_id)
) ENGINE=InnoDB;

CREATE TABLE product_images (
    image_id   INT UNSIGNED NOT NULL AUTO_INCREMENT,
    product_id INT UNSIGNED NOT NULL,
    url        VARCHAR(255) NOT NULL,
    is_main    TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (image_id),
    KEY idx_images_product (product_id),
    CONSTRAINT fk_images_product FOREIGN KEY (product_id) REFERENCES products (product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE users (
    user_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
    email         VARCHAR(120) NOT NULL,
    password_hash CHAR(60)     NOT NULL,
    full_name     VARCHAR(100) NOT NULL,
    phone         VARCHAR(20)  NULL,
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB;

CREATE TABLE search_queries (
    query_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id       INT UNSIGNED NULL,
    query_text    VARCHAR(200) NOT NULL,
    results_count INT UNSIGNED NOT NULL DEFAULT 0,
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (query_id),
    KEY idx_search_user (user_id),
    KEY idx_search_query_text (query_text),
    CONSTRAINT fk_search_user FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE reviews (
    review_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
    product_id INT UNSIGNED NOT NULL,
    user_id    INT UNSIGNED NOT NULL,
    rating     TINYINT UNSIGNED NOT NULL,
    comment    TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (review_id),
    UNIQUE KEY uq_reviews_product_user (product_id, user_id),
    KEY idx_reviews_user (user_id),
    KEY idx_reviews_rating_created (rating, created_at),
    CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES products (product_id) ON DELETE CASCADE,
    CONSTRAINT fk_reviews_user    FOREIGN KEY (user_id)    REFERENCES users (user_id) ON DELETE CASCADE,
    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE TABLE favorites (
    user_id    INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    added_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, product_id),
    KEY idx_favorites_product (product_id),
    CONSTRAINT fk_fav_user    FOREIGN KEY (user_id)    REFERENCES users (user_id) ON DELETE CASCADE,
    CONSTRAINT fk_fav_product FOREIGN KEY (product_id) REFERENCES products (product_id) ON DELETE CASCADE
) ENGINE=InnoDB;

INSERT INTO categories (category_id, parent_id, name, slug) VALUES
(1, NULL, 'Електроніка', 'electronics'),
(2, 1, 'Смартфони', 'smartphones'),
(3, 1, 'Ноутбуки', 'laptops'),
(4, NULL, 'Побутова техніка', 'appliances'),
(5, 4, 'Холодильники', 'fridges'),
(6, 4, 'Пральні машини', 'washing-machines'),
(7, 1, 'Навушники', 'headphones'),
(8, 1, 'Телевізори', 'tvs'),
(9, 1, 'Планшети', 'tablets'),
(10, 4, 'Пилососи', 'vacuum-cleaners'),
(11, 4, 'Мікрохвильові печі','microwaves'),
(12, 1, 'Аксесуари', 'accessories');

INSERT INTO brands (brand_id, name, country) VALUES
(1, 'Apple', 'США'),
(2, 'Samsung', 'Південна Корея'),
(3, 'Lenovo', 'Китай'),
(4, 'Bosch', 'Німеччина'),
(5, 'LG', 'Південна Корея'),
(6, 'Xiaomi', 'Китай'),
(7, 'Sony', 'Японія'),
(8, 'Philips', 'Нідерланди'),
(9, 'Asus', 'Тайвань'),
(10, 'Dyson', 'Велика Британія');

INSERT INTO sellers (seller_id, name, rating) VALUES
(1, 'Rozetka', 4.9),
(2, 'TechStore', 4.7),
(3, 'ElectroWorld', 4.5),
(4, 'HomeTech', 4.6),
(5, 'GadgetHub', 4.3),
(6, 'MobiMarket', 4.8),
(7, 'ComfortHome', 4.4),
(8, 'DigitalPlaza', 4.2),
(9, 'SmartLife', 4.6),
(10, 'KyivElectro', 4.1);

INSERT INTO products (product_id, category_id, brand_id, seller_id, sku, name, description, price, stock_qty) VALUES
(1, 2, 1, 1, 'APL-IP15-128', 'Смартфон Apple iPhone 15 128GB', 'Смартфон з чипом A16 Bionic, камерою 48 Мп та портом USB-C.', 39999.00, 25),
(2, 2, 2, 2, 'SAM-S24-256', 'Смартфон Samsung Galaxy S24 256GB', 'Флагманський смартфон з екраном Dynamic AMOLED 2X та ШІ-функціями.', 36999.00, 18),
(3, 2, 6, 3, 'XIA-RN13-128', 'Смартфон Xiaomi Redmi Note 13 128GB', 'Бюджетний смартфон з AMOLED-екраном 120 Гц та камерою 108 Мп.', 9999.00, 60),
(4, 3, 3, 3, 'LEN-IP3-15', 'Ноутбук Lenovo IdeaPad 3 15"', 'Ноутбук для роботи та навчання, процесор AMD Ryzen 5, SSD 512 ГБ.', 24999.00, 12),
(5, 5, 2, 4, 'SAM-RB34', 'Холодильник Samsung RB34', 'Двокамерний холодильник з системою No Frost та інверторним компресором.', 22999.00, 9),
(6, 6, 4, 4, 'BSH-WAN2426', 'Пральна машина Bosch WAN2426', 'Пральна машина із завантаженням до 8 кг та швидким пранням.', 19999.00, 7),
(7, 8, 5, 3, 'LG-OLED55', 'Телевізор LG OLED55 4K', 'OLED-телевізор 55 дюймів з роздільною здатністю 4K та Smart TV.', 54999.00, 5),
(8, 7, 6, 5, 'XIA-BUDS5', 'Навушники Xiaomi Redmi Buds 5', 'Бездротові навушники з активним шумозаглушенням.', 1299.00, 80),
(9, 7, 1, 1, 'APL-APP2', 'Навушники Apple AirPods Pro 2', 'Бездротові навушники з адаптивним шумозаглушенням і кейсом MagSafe.', 9499.00, 30),
(10, 5, 5, 4, 'LG-GAB459', 'Холодильник LG GA-B459', 'Двокамерний холодильник з технологією Total No Frost.', 21999.00, 8),
(11, 7, 7, 2, 'SNY-WH1000XM5', 'Навушники Sony WH-1000XM5', 'Повнорозмірні бездротові навушники з провідним шумозаглушенням.', 13499.00, 15),
(12, 10, 10, 2, 'DYS-V15', 'Пилосос Dyson V15 Detect', 'Бездротовий пилосос з лазерною підсвіткою та датчиком пилу.', 27999.00, 6);

INSERT INTO attributes (attribute_id, name, unit) VALUES
(1, 'Діагональ екрана', 'дюйм'),
(2, 'Вбудована пам''ять', 'ГБ'),
(3, 'Оперативна пам''ять', 'ГБ'),
(4, 'Колір', NULL),
(5, 'Загальний об''єм', 'л'),
(6, 'Клас енергоспоживання', NULL),
(7, 'Максимальне завантаження','кг'),
(8, 'Процесор', NULL),
(9, 'Тип підключення', NULL),
(10, 'Гарантія', 'міс');

INSERT INTO category_attributes (category_id, attribute_id, is_filterable) VALUES
(2, 1, 1), (2, 2, 1), (2, 3, 1), (2, 4, 1),
(3, 1, 1), (3, 3, 1), (3, 8, 1),
(5, 5, 1), (5, 6, 1),
(6, 6, 1), (6, 7, 1),
(7, 9, 1),
(7, 4, 1),
(8, 1, 1);

INSERT INTO product_attribute_values (product_id, attribute_id, value) VALUES
(1, 1, '6.1'), (1, 2, '128'),
(2, 1, '6.2'), (2, 2, '256'), (2, 3, '8'),
(3, 1, '6.67'), (3, 2, '128'),
(4, 1, '15.6'), (4, 8, 'AMD Ryzen 5'),
(5, 5, '344'), (5, 6, 'A++'),
(6, 7, '8'),
(7, 1, '55'),
(8, 9, 'Bluetooth'),
(9, 9, 'Bluetooth');

INSERT INTO product_images (image_id, product_id, url, is_main) VALUES
(1, 1, '/img/iphone15-1.jpg', 1),
(2, 1, '/img/iphone15-2.jpg', 0),
(3, 2, '/img/s24-1.jpg', 1),
(4, 3, '/img/redmi-note13.jpg', 1),
(5, 4, '/img/ideapad3.jpg', 1),
(6, 5, '/img/samsung-rb34.jpg', 1),
(7, 6, '/img/bosch-wan2426.jpg', 1),
(8, 7, '/img/lg-oled55.jpg', 1),
(9, 8, '/img/redmi-buds5.jpg', 1),
(10, 9, '/img/airpods-pro2.jpg', 1),
(11, 11, '/img/sony-xm5.jpg', 1),
(12, 12, '/img/dyson-v15.jpg', 1);

INSERT INTO users (user_id, email, password_hash, full_name, phone) VALUES
(1, 'ivan.petrenko@example.com', REPEAT('a',60), 'Іван Петренко', '+380501112233'),
(2, 'olena.koval@example.com', REPEAT('b',60), 'Олена Коваль', '+380672223344'),
(3, 'andriy.shevchenko@example.com',REPEAT('c',60), 'Андрій Шевченко', '+380933334455'),
(4, 'maria.bondar@example.com', REPEAT('d',60), 'Марія Бондар', NULL),
(5, 'oleh.melnyk@example.com', REPEAT('e',60), 'Олег Мельник', '+380504445566'),
(6, 'natalia.kravchuk@example.com', REPEAT('f',60), 'Наталія Кравчук', '+380975556677'),
(7, 'taras.lysenko@example.com', REPEAT('g',60), 'Тарас Лисенко', '+380636667788'),
(8, 'iryna.moroz@example.com', REPEAT('h',60), 'Ірина Мороз', '+380507778899'),
(9, 'yurii.tkachenko@example.com', REPEAT('i',60), 'Юрій Ткаченко', NULL),
(10, 'sofiia.hrytsenko@example.com', REPEAT('j',60), 'Софія Гриценко', '+380679990011');

INSERT INTO search_queries (query_id, user_id, query_text, results_count) VALUES
(1, 1, 'iphone', 1),
(2, 2, 'холодильник', 2),
(3, NULL, 'навушники', 3),
(4, 3, 'samsung', 2),
(5, 4, 'ноутбук lenovo', 1),
(6, NULL, 'пральна машина', 1),
(7, 5, 'телевізор 55', 1),
(8, 6, 'смартфон xiaomi', 1),
(9, 7, 'пилосос dyson', 1),
(10, 8, 'sony навушники', 1),
(11, 9, 'смартфон', 3),
(12, 10, 'airpods', 1);

INSERT INTO reviews (review_id, product_id, user_id, rating, comment) VALUES
(1, 1, 1, 5, 'Чудовий смартфон, камера дуже сподобалась.'),
(2, 1, 2, 4, 'Гарний, але дорогий.'),
(3, 2, 3, 5, 'Екран просто супер.'),
(4, 3, 4, 4, 'Своїх грошей вартий.'),
(5, 5, 5, 5, 'Тихий і місткий холодильник.'),
(6, 6, 6, 4, 'Пере добре, трохи шумить при віджимі.'),
(7, 9, 1, 5, 'Шумозаглушення на висоті.'),
(8, 8, 2, 3, 'Нормально за свої гроші.'),
(9, 4, 7, 4, 'Для навчання підходить.'),
(10, 7, 8, 5, 'Неймовірна картинка.'),
(11, 11, 9, 5, 'Найкращі навушники, які я мав.'),
(12, 12, 10, 4, 'Потужний, але важкуватий.');

INSERT INTO favorites (user_id, product_id) VALUES
(1, 2), (1, 7), (2, 1), (2, 11), (3, 4), (4, 9),
(5, 6), (6, 11), (7, 12), (8, 1), (9, 3), (10, 5);

-- Перевірочні запити
SELECT product_id, name, price FROM products
WHERE MATCH(name, description) AGAINST ('смартфон*' IN BOOLEAN MODE);

WITH RECURSIVE cat_tree AS (
    SELECT category_id FROM categories WHERE slug = 'electronics'
    UNION ALL
    SELECT c.category_id FROM categories c JOIN cat_tree t ON c.parent_id = t.category_id
)
SELECT p.name, p.price, b.name AS brand
FROM products p JOIN brands b ON b.brand_id = p.brand_id
WHERE p.category_id IN (SELECT category_id FROM cat_tree)
ORDER BY p.price;

SELECT p.name, ROUND(AVG(r.rating),1) AS avg_rating, COUNT(r.review_id) AS reviews
FROM products p LEFT JOIN reviews r ON r.product_id = p.product_id
GROUP BY p.product_id, p.name ORDER BY avg_rating DESC;

SELECT p.name, COUNT(*) AS in_favorites
FROM favorites f JOIN products p ON p.product_id = f.product_id
GROUP BY p.product_id, p.name ORDER BY in_favorites DESC;

SHOW INDEX FROM products;
