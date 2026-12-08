
SET NAMES utf8mb4;
USE rozetka_lab4;


CREATE TABLE IF NOT EXISTS product_review (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    author     VARCHAR(100) NOT NULL,
    rating     TINYINT NOT NULL,
    comment    TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS product_audit (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    old_name   VARCHAR(255),
    new_name   VARCHAR(255),
    old_price  DECIMAL(10,2),
    new_price  DECIMAL(10,2),
    changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$

DROP TRIGGER IF EXISTS trg_review_bi$$
CREATE TRIGGER trg_review_bi BEFORE INSERT ON product_review
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM product WHERE id = NEW.product_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'product_review: product_id не існує в таблиці product';
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_review_bu$$
CREATE TRIGGER trg_review_bu BEFORE UPDATE ON product_review
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM product WHERE id = NEW.product_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'product_review: product_id не існує в таблиці product';
    END IF;
END$$


DROP TRIGGER IF EXISTS trg_product_bd$$
CREATE TRIGGER trg_product_bd BEFORE DELETE ON product
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM product_review WHERE product_id = OLD.id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'product: є пов''язані відгуки, видалення заборонено';
    END IF;
END$$




DROP PROCEDURE IF EXISTS sp_insert_customer$$
CREATE PROCEDURE sp_insert_customer(
    IN p_first_name VARCHAR(100),
    IN p_last_name  VARCHAR(100),
    IN p_email      VARCHAR(255),
    IN p_city       VARCHAR(100)
)
BEGIN
    INSERT INTO customer (first_name, last_name, email, city)
    VALUES (p_first_name, p_last_name, p_email, p_city);
    SELECT LAST_INSERT_ID() AS new_id;
END$$

DROP PROCEDURE IF EXISTS sp_add_order_item$$
CREATE PROCEDURE sp_add_order_item(
    IN p_order_id     INT,
    IN p_product_name VARCHAR(255),
    IN p_quantity     INT
)
BEGIN
    DECLARE v_product_id INT DEFAULT NULL;

    IF NOT EXISTS (SELECT 1 FROM orders WHERE id = p_order_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Замовлення не існує';
    END IF;

    SELECT id INTO v_product_id FROM product WHERE name = p_product_name LIMIT 1;
    IF v_product_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Товар з такою назвою не існує';
    END IF;

    INSERT INTO order_item (order_id, product_id, quantity)
    VALUES (p_order_id, v_product_id, p_quantity)
    ON DUPLICATE KEY UPDATE quantity = quantity + p_quantity;
END$$


DROP PROCEDURE IF EXISTS sp_insert_noname_categories$$
CREATE PROCEDURE sp_insert_noname_categories()
BEGIN
    DECLARE v_n   INT;
    DECLARE v_end INT;

    SELECT IFNULL(MAX(id), 0) + 1 INTO v_n FROM category;
    SET v_end = v_n + 9;

    WHILE v_n <= v_end DO
        INSERT INTO category (name) VALUES (CONCAT('Noname', v_n));
        SET v_n = v_n + 1;
    END WHILE;
END$$


DROP FUNCTION IF EXISTS fn_product_stat$$
CREATE FUNCTION fn_product_stat(p_func VARCHAR(3))
RETURNS DECIMAL(15,2)
READS SQL DATA
BEGIN
    DECLARE v DECIMAL(15,2);

    SET p_func = UPPER(p_func);
    IF p_func = 'MAX' THEN
        SELECT MAX(price) INTO v FROM product;
    ELSEIF p_func = 'MIN' THEN
        SELECT MIN(price) INTO v FROM product;
    ELSEIF p_func = 'SUM' THEN
        SELECT SUM(price) INTO v FROM product;
    ELSEIF p_func = 'AVG' THEN
        SELECT AVG(price) INTO v FROM product;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Допустимо: MAX, MIN, SUM, AVG';
    END IF;
    RETURN v;
END$$

DROP PROCEDURE IF EXISTS sp_product_stat$$
CREATE PROCEDURE sp_product_stat(IN p_func VARCHAR(3))
BEGIN
    SELECT UPPER(p_func) AS func, fn_product_stat(p_func) AS result;
END$$


DROP PROCEDURE IF EXISTS sp_split_product_table$$
CREATE PROCEDURE sp_split_product_table()
BEGIN
    DECLARE done    INT DEFAULT 0;
    DECLARE v_id    INT;
    DECLARE v_stamp VARCHAR(20);
    DECLARE v_t1    VARCHAR(64);
    DECLARE v_t2    VARCHAR(64);
    DECLARE cur CURSOR FOR SELECT id FROM product;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    SET v_stamp = DATE_FORMAT(NOW(), '%Y%m%d_%H%i%s');
    SET v_t1 = CONCAT('product_', v_stamp, '_a');
    SET v_t2 = CONCAT('product_', v_stamp, '_b');

    SET @q = CONCAT('CREATE TABLE `', v_t1, '` LIKE product');
    PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;
    SET @q = CONCAT('CREATE TABLE `', v_t2, '` LIKE product');
    PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_id;
        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        IF RAND() < 0.5 THEN
            SET @q = CONCAT('INSERT INTO `', v_t1, '` SELECT * FROM product WHERE id = ', v_id);
        ELSE
            SET @q = CONCAT('INSERT INTO `', v_t2, '` SELECT * FROM product WHERE id = ', v_id);
        END IF;
        PREPARE s FROM @q; EXECUTE s; DEALLOCATE PREPARE s;
    END LOOP;
    CLOSE cur;

    SELECT v_t1 AS table_a, v_t2 AS table_b;
END$$



DROP TRIGGER IF EXISTS trg_customer_bd$$
CREATE TRIGGER trg_customer_bd BEFORE DELETE ON customer
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'customer: видалення рядків заборонено';
END$$


DROP TRIGGER IF EXISTS trg_product_au$$
CREATE TRIGGER trg_product_au AFTER UPDATE ON product
FOR EACH ROW
BEGIN
    INSERT INTO product_audit (product_id, old_name, new_name, old_price, new_price)
    VALUES (OLD.id, OLD.name, NEW.name, OLD.price, NEW.price);
END$$


DROP TRIGGER IF EXISTS trg_category_bi$$
CREATE TRIGGER trg_category_bi BEFORE INSERT ON category
FOR EACH ROW
BEGIN
    IF NEW.name LIKE '%00' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'category.name не може закінчуватися на 00';
    END IF;
END$$

DELIMITER ;
