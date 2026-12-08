-- ===== Частина 1. БД «Комп. фірма», «Кораблі», «Аеропорт» =====

-- Завдання 1
SELECT *
FROM PC
WHERE speed >= 500 AND price < 800
ORDER BY price DESC, code;

-- Завдання 2
SELECT model
FROM Product
WHERE type = 'PC' AND model LIKE '%1%1%'
ORDER BY model;

-- Завдання 3
SELECT s.name, c.displacement
FROM Ships s
JOIN Classes c ON c.class = s.class
ORDER BY s.name;

-- Завдання 4
SELECT model, price
FROM Laptop
WHERE price > ALL (SELECT price FROM PC)
ORDER BY price DESC;

-- Завдання 5
SELECT DISTINCT p.maker
FROM Product p
JOIN Laptop l ON l.model = p.model
WHERE l.speed <= 500
ORDER BY p.maker;

-- Завдання 6
SELECT CONCAT('name: ', name) AS name,
       CONCAT('class: ', class) AS class,
       CONCAT('launched: ', launched) AS launched
FROM Ships
ORDER BY name;

-- Завдання 7
WITH rostov_flights AS (
    SELECT pt.`date` AS flight_date,
           COUNT(DISTINCT pt.trip_no) AS flights_count
    FROM Pass_in_trip pt
    JOIN Trip t ON t.trip_no = pt.trip_no
    WHERE TRIM(t.town_from) = 'Rostov'
    GROUP BY pt.`date`
)
SELECT DATE(flight_date) AS `date`, flights_count
FROM rostov_flights
WHERE flights_count = (SELECT MAX(flights_count) FROM rostov_flights)
ORDER BY flight_date;

-- Завдання 8
SELECT maker, min_speed
FROM (
    SELECT DISTINCT p.maker,
           (SELECT MIN(l.speed)
            FROM Laptop l
            JOIN Product p2 ON p2.model = l.model
            WHERE p2.maker = p.maker) AS min_speed
    FROM Product p
    WHERE p.type = 'Laptop'
) t
WHERE min_speed >= 600;

-- Завдання 9
SELECT name, numGuns, bore, displacement, type, country, launched, class
FROM (
    SELECT s.name, c.numGuns, c.bore, c.displacement, c.type, c.country, s.launched, s.class,
           (CASE WHEN c.numGuns = 8 THEN 1 ELSE 0 END
          + CASE WHEN c.bore = 15 THEN 1 ELSE 0 END
          + CASE WHEN c.displacement = 32000 THEN 1 ELSE 0 END
          + CASE WHEN c.type = 'bb' THEN 1 ELSE 0 END
          + CASE WHEN c.country = 'USA' THEN 1 ELSE 0 END
          + CASE WHEN s.launched = 1915 THEN 1 ELSE 0 END
          + CASE WHEN s.class = 'Kongo' THEN 1 ELSE 0 END) AS matched
    FROM Ships s
    JOIN Classes c ON c.class = s.class
) t
WHERE matched >= 4;

-- Завдання 10
SELECT class, COUNT(*) AS ships_count
FROM (
    SELECT s.name, s.class
    FROM Ships s
    UNION
    SELECT o.ship, o.ship
    FROM Outcomes o
    WHERE EXISTS (SELECT 1 FROM Classes c WHERE c.class = o.ship)
      AND NOT EXISTS (SELECT 1 FROM Ships s2 WHERE s2.name = o.ship)
) all_ships
GROUP BY class
HAVING COUNT(*) IN (1, 2)
ORDER BY class;

-- ===== Частина 2. БД rozetka.ua =====

-- Завдання 1
WITH RECURSIVE cat_tree AS (
    SELECT category_id FROM categories WHERE name = 'Побутова техніка'
    UNION ALL
    SELECT c.category_id
    FROM categories c
    JOIN cat_tree t ON c.parent_id = t.category_id
)
SELECT p.product_id, p.name, c.name AS category, p.price
FROM products p
JOIN categories c ON c.category_id = p.category_id
WHERE p.category_id IN (SELECT category_id FROM cat_tree)
  AND p.price > 1000
ORDER BY p.price;

-- Завдання 2
SELECT c.name AS category,
       ROUND(AVG(p.price), 2) AS avg_price
FROM categories c
JOIN products p ON p.category_id = c.category_id
GROUP BY c.category_id, c.name
ORDER BY avg_price DESC;

-- Завдання 3
SELECT c.name AS subcategory,
       COUNT(p.product_id) AS products_count
FROM categories c
JOIN products p ON p.category_id = c.category_id
WHERE c.parent_id IS NOT NULL
GROUP BY c.category_id, c.name
HAVING COUNT(p.product_id) > 10;

-- Завдання 3 (демонстрація)
SELECT c.name AS subcategory,
       COUNT(p.product_id) AS products_count
FROM categories c
JOIN products p ON p.category_id = c.category_id
WHERE c.parent_id IS NOT NULL
GROUP BY c.category_id, c.name
HAVING COUNT(p.product_id) > 1
ORDER BY products_count DESC, subcategory;

-- Завдання 4
SELECT p.name AS product_name,
       c.name AS category,
       p.description,
       b.name AS brand,
       ROUND(AVG(r.rating), 1) AS avg_rating,
       p.stock_qty,
       CASE WHEN p.stock_qty > 0 THEN 'В наявності'
            ELSE 'Немає в наявності' END AS availability
FROM products p
JOIN categories c ON c.category_id = p.category_id
JOIN brands b ON b.brand_id = p.brand_id
LEFT JOIN reviews r ON r.product_id = p.product_id
GROUP BY p.product_id, p.name, c.name, p.description, b.name, p.stock_qty
ORDER BY p.product_id;

-- Завдання 5
SELECT p.name,
       c.name AS category,
       p.price,
       (SELECT ROUND(AVG(p2.price), 2)
        FROM products p2
        WHERE p2.category_id = p.category_id) AS category_avg_price
FROM products p
JOIN categories c ON c.category_id = p.category_id
WHERE p.price > (SELECT AVG(p2.price)
                 FROM products p2
                 WHERE p2.category_id = p.category_id)
ORDER BY c.name, p.price DESC;
