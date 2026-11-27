USE `concert_ua_db`;

-- ============================================================================
-- 1. Додаткова таблиця (зв'язок 1:M з таблицею events без фізичного FK)
--    та службові таблиці-журнали для тригерів
-- ============================================================================

CREATE TABLE IF NOT EXISTS `event_reviews` (
  `review_id` INT NOT NULL AUTO_INCREMENT,
  `event_id` INT NOT NULL,
  `author_name` VARCHAR(100) NOT NULL,
  `rating` TINYINT NOT NULL,
  `comment` VARCHAR(500) NULL DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`review_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `venues_delete_log` (
  `log_id` INT NOT NULL AUTO_INCREMENT,
  `venue_id` INT NOT NULL,
  `venue_name` VARCHAR(150) NOT NULL,
  `city` VARCHAR(100) NOT NULL,
  `deleted_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `orders_update_log` (
  `log_id` INT NOT NULL AUTO_INCREMENT,
  `order_id` INT NOT NULL,
  `old_status` VARCHAR(20) NOT NULL,
  `new_status` VARCHAR(20) NOT NULL,
  `old_total` DECIMAL(10,2) NOT NULL,
  `new_total` DECIMAL(10,2) NOT NULL,
  `modified_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO `event_reviews` (`review_id`, `event_id`, `author_name`, `rating`, `comment`) VALUES
(1, 1, 'Олена Коваленко', 5, 'Неймовірний звук та атмосфера!'),
(2, 2, 'Іван Шевченко', 5, 'Потужне світлове шоу.'),
(3, 3, 'Надія Бондар', 4, 'Гарний виступ, але довга черга на вході.');

DELIMITER $$

-- ============================================================================
-- 2. Тригери для забезпечення цілісності зв'язку 1:M (events -> event_reviews)
--    замість фізичного зовнішнього ключа
-- ============================================================================

DROP TRIGGER IF EXISTS `trg_event_reviews_bi_fk`$$
CREATE TRIGGER `trg_event_reviews_bi_fk`
BEFORE INSERT ON `event_reviews`
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM `events` WHERE `event_id` = NEW.`event_id`) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Referential integrity error: event_id does not exist in events';
    END IF;
END$$

DROP TRIGGER IF EXISTS `trg_event_reviews_bu_fk`$$
CREATE TRIGGER `trg_event_reviews_bu_fk`
BEFORE UPDATE ON `event_reviews`
FOR EACH ROW
BEGIN
    IF NEW.`event_id` <> OLD.`event_id` THEN
        IF NOT EXISTS (SELECT 1 FROM `events` WHERE `event_id` = NEW.`event_id`) THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Referential integrity error: new event_id does not exist in events';
        END IF;
    END IF;
END$$

DROP TRIGGER IF EXISTS `trg_events_bd_fk_reviews`$$
CREATE TRIGGER `trg_events_bd_fk_reviews`
BEFORE DELETE ON `events`
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM `event_reviews` WHERE `event_id` = OLD.`event_id`) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Referential integrity error: cannot delete event with existing reviews';
    END IF;
END$$

DROP TRIGGER IF EXISTS `trg_events_au_fk_reviews`$$
CREATE TRIGGER `trg_events_au_fk_reviews`
AFTER UPDATE ON `events`
FOR EACH ROW
BEGIN
    IF NEW.`event_id` <> OLD.`event_id` THEN
        UPDATE `event_reviews`
        SET `event_id` = NEW.`event_id`
        WHERE `event_id` = OLD.`event_id`;
    END IF;
END$$

-- ============================================================================
-- 3. Три довільні тригери для таблиць поточної БД
-- ============================================================================

-- Тригер 1: таблиця-журнал зі штампом часу при видаленні з venues
DROP TRIGGER IF EXISTS `trg_venues_after_delete_log`$$
CREATE TRIGGER `trg_venues_after_delete_log`
AFTER DELETE ON `venues`
FOR EACH ROW
BEGIN
    INSERT INTO `venues_delete_log` (`venue_id`, `venue_name`, `city`, `deleted_at`)
    VALUES (OLD.`venue_id`, OLD.`name`, OLD.`city`, CURRENT_TIMESTAMP);
END$$

-- Тригер 2: таблиця-журнал зі штампом часу при модифікації orders
DROP TRIGGER IF EXISTS `trg_orders_after_update_log`$$
CREATE TRIGGER `trg_orders_after_update_log`
AFTER UPDATE ON `orders`
FOR EACH ROW
BEGIN
    INSERT INTO `orders_update_log` (
        `order_id`, `old_status`, `new_status`, `old_total`, `new_total`, `modified_at`
    ) VALUES (
        OLD.`order_id`, OLD.`order_status`, NEW.`order_status`,
        OLD.`total_amount`, NEW.`total_amount`, CURRENT_TIMESTAMP
    );
END$$

-- Тригер 3: заборонити видалення стрічок з таблиці payments
DROP TRIGGER IF EXISTS `trg_payments_forbid_delete`$$
CREATE TRIGGER `trg_payments_forbid_delete`
BEFORE DELETE ON `payments`
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Deleting payment records from payments table is forbidden';
END$$

-- ============================================================================
-- 4. Користувацька функція (MIN, MAX, SUM, AVG для tickets.price)
-- ============================================================================

DROP FUNCTION IF EXISTS `fn_ticket_price_stat`$$
CREATE FUNCTION `fn_ticket_price_stat`(p_stat_type VARCHAR(10))
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_result DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_op VARCHAR(10);

    SET v_op = UPPER(IFNULL(p_stat_type, 'AVG'));

    IF v_op = 'MAX' THEN
        SELECT IFNULL(MAX(`price`), 0.00) INTO v_result FROM `tickets`;
    ELSEIF v_op = 'MIN' THEN
        SELECT IFNULL(MIN(`price`), 0.00) INTO v_result FROM `tickets`;
    ELSEIF v_op = 'SUM' THEN
        SELECT IFNULL(SUM(`price`), 0.00) INTO v_result FROM `tickets`;
    ELSE
        SELECT IFNULL(AVG(`price`), 0.00) INTO v_result FROM `tickets`;
    END IF;

    RETURN v_result;
END$$

-- ============================================================================
-- 5. Збережені процедури (5 штук, включно з курсором)
-- ============================================================================

-- Процедура 1: параметризована вставка нових значень у таблицю artists
DROP PROCEDURE IF EXISTS `sp_insert_artist`$$
CREATE PROCEDURE `sp_insert_artist`(
    IN p_name VARCHAR(150),
    IN p_genre VARCHAR(100),
    IN p_country VARCHAR(100),
    IN p_description TEXT
)
BEGIN
    DECLARE v_country VARCHAR(100);
    SET v_country = IFNULL(NULLIF(p_country, ''), 'Україна');

    INSERT INTO `artists` (`name`, `genre`, `country`, `description`)
    VALUES (p_name, p_genre, v_country, p_description);

    SELECT `artist_id`, `name`, `genre`, `country`, `description`
    FROM `artists`
    WHERE `artist_id` = LAST_INSERT_ID();
END$$

-- Процедура 2: реалізація зв'язку M:M (event_artists) за реально існуючими назвами
DROP PROCEDURE IF EXISTS `sp_link_event_artist_by_names`$$
CREATE PROCEDURE `sp_link_event_artist_by_names`(
    IN p_event_title VARCHAR(200),
    IN p_artist_name VARCHAR(150),
    IN p_performance_time TIME,
    IN p_is_headliner TINYINT(1)
)
BEGIN
    DECLARE v_event_id INT DEFAULT NULL;
    DECLARE v_artist_id INT DEFAULT NULL;

    SELECT `event_id` INTO v_event_id
    FROM `events`
    WHERE `title` = p_event_title
    LIMIT 1;

    IF v_event_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Event with the specified title was not found';
    END IF;

    SELECT `artist_id` INTO v_artist_id
    FROM `artists`
    WHERE `name` = p_artist_name
    LIMIT 1;

    IF v_artist_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Artist with the specified name was not found';
    END IF;

    INSERT INTO `event_artists` (`event_id`, `artist_id`, `performance_time`, `is_headliner`)
    VALUES (v_event_id, v_artist_id, p_performance_time, IFNULL(p_is_headliner, 0));

    SELECT `event_id`, `artist_id`, `performance_time`, `is_headliner`
    FROM `event_artists`
    WHERE `event_id` = v_event_id AND `artist_id` = v_artist_id;
END$$

-- Процедура 3 ("пакет"): вставка 10 стрічок у форматі Noname<№> у таблицю artists
DROP PROCEDURE IF EXISTS `sp_insert_noname_artists`$$
CREATE PROCEDURE `sp_insert_noname_artists`(
    IN p_start_num INT
)
BEGIN
    DECLARE v_i INT DEFAULT 0;
    DECLARE v_num INT;
    DECLARE v_base INT;

    SET v_base = IFNULL(p_start_num, 1);

    WHILE v_i < 10 DO
        SET v_num = v_base + v_i;
        INSERT INTO `artists` (`name`, `genre`, `country`, `description`)
        VALUES (
            CONCAT('Noname', v_num),
            'Unknown',
            'Україна',
            CONCAT('Auto-generated record #', v_num)
        );
        SET v_i = v_i + 1;
    END WHILE;

    SELECT `artist_id`, `name`, `genre`, `country`, `description`
    FROM `artists`
    ORDER BY `artist_id` DESC
    LIMIT 10;
END$$

-- Процедура 4: виклик користувацької функції fn_ticket_price_stat у SELECT
DROP PROCEDURE IF EXISTS `sp_get_ticket_price_stats`$$
CREATE PROCEDURE `sp_get_ticket_price_stats`()
BEGIN
    SELECT
        `fn_ticket_price_stat`('MIN') AS `min_price`,
        `fn_ticket_price_stat`('MAX') AS `max_price`,
        `fn_ticket_price_stat`('SUM') AS `sum_price`,
        `fn_ticket_price_stat`('AVG') AS `avg_price`;
END$$

-- Процедура 5: курсор із динамічним створенням 2 таблиць зі штампом часу
-- та випадковим пострічковим копіюванням даних із таблиці artists
DROP PROCEDURE IF EXISTS `sp_split_artists_by_cursor`$$
CREATE PROCEDURE `sp_split_artists_by_cursor`()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_artist_id INT;
    DECLARE v_name VARCHAR(150);
    DECLARE v_genre VARCHAR(100);
    DECLARE v_country VARCHAR(100);
    DECLARE v_description TEXT;
    DECLARE v_ts VARCHAR(32);
    DECLARE v_count1 INT DEFAULT 0;
    DECLARE v_count2 INT DEFAULT 0;

    DECLARE cur_artists CURSOR FOR
        SELECT `artist_id`, `name`, `genre`, `country`, `description`
        FROM `artists`;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    SET v_ts = DATE_FORMAT(NOW(6), '%Y%m%d_%H%i%s_%f');
    SET @tbl1 = CONCAT('artists_split_1_', v_ts);
    SET @tbl2 = CONCAT('artists_split_2_', v_ts);

    SET @sql_c1 = CONCAT('CREATE TABLE `', @tbl1, '` LIKE `artists`');
    PREPARE stmt_c1 FROM @sql_c1;
    EXECUTE stmt_c1;
    DEALLOCATE PREPARE stmt_c1;

    SET @sql_c2 = CONCAT('CREATE TABLE `', @tbl2, '` LIKE `artists`');
    PREPARE stmt_c2 FROM @sql_c2;
    EXECUTE stmt_c2;
    DEALLOCATE PREPARE stmt_c2;

    SET @sql_i1 = CONCAT(
        'INSERT INTO `', @tbl1, '` (`artist_id`, `name`, `genre`, `country`, `description`) VALUES (?, ?, ?, ?, ?)'
    );
    PREPARE stmt_i1 FROM @sql_i1;

    SET @sql_i2 = CONCAT(
        'INSERT INTO `', @tbl2, '` (`artist_id`, `name`, `genre`, `country`, `description`) VALUES (?, ?, ?, ?, ?)'
    );
    PREPARE stmt_i2 FROM @sql_i2;

    OPEN cur_artists;
    read_loop: LOOP
        FETCH cur_artists INTO v_artist_id, v_name, v_genre, v_country, v_description;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET @p_id = v_artist_id;
        SET @p_name = v_name;
        SET @p_genre = v_genre;
        SET @p_country = v_country;
        SET @p_desc = v_description;

        IF RAND() < 0.5 THEN
            EXECUTE stmt_i1 USING @p_id, @p_name, @p_genre, @p_country, @p_desc;
            SET v_count1 = v_count1 + 1;
        ELSE
            EXECUTE stmt_i2 USING @p_id, @p_name, @p_genre, @p_country, @p_desc;
            SET v_count2 = v_count2 + 1;
        END IF;
    END LOOP;
    CLOSE cur_artists;

    DEALLOCATE PREPARE stmt_i1;
    DEALLOCATE PREPARE stmt_i2;

    SELECT @tbl1 AS `table_1`, @tbl2 AS `table_2`,
           v_count1 AS `rows_in_table_1`, v_count2 AS `rows_in_table_2`;
END$$

DELIMITER ;
