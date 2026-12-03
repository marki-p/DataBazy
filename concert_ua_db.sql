SET @OLD_UNIQUE_CHECKS = @@UNIQUE_CHECKS, UNIQUE_CHECKS = 0;
SET @OLD_FOREIGN_KEY_CHECKS = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;
SET @OLD_SQL_MODE = @@SQL_MODE, SQL_MODE = 'STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

CREATE DATABASE IF NOT EXISTS `concert_ua_db`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `concert_ua_db`;

DROP TABLE IF EXISTS `payments`;
DROP TABLE IF EXISTS `order_items`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `tickets`;
DROP TABLE IF EXISTS `seats`;
DROP TABLE IF EXISTS `event_artists`;
DROP TABLE IF EXISTS `events`;
DROP TABLE IF EXISTS `customers`;
DROP TABLE IF EXISTS `artists`;
DROP TABLE IF EXISTS `venues`;
DROP TABLE IF EXISTS `transfers`;
DROP TABLE IF EXISTS `seat_sectors`;
DROP TABLE IF EXISTS `delivery_methods`;
DROP TABLE IF EXISTS `cities`;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE IF NOT EXISTS `venues` (
  `venue_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(150) NOT NULL,
  `city` VARCHAR(100) NOT NULL,
  `address` VARCHAR(255) NOT NULL,
  `capacity` INT NOT NULL,
  `contact_phone` VARCHAR(30) NULL DEFAULT NULL,
  PRIMARY KEY (`venue_id`)
);

CREATE TABLE IF NOT EXISTS `artists` (
  `artist_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(150) NOT NULL,
  `genre` VARCHAR(100) NOT NULL,
  `country` VARCHAR(100) NOT NULL DEFAULT 'Україна',
  `description` TEXT NULL DEFAULT NULL,
  PRIMARY KEY (`artist_id`)
);

CREATE TABLE IF NOT EXISTS `events` (
  `event_id` INT NOT NULL AUTO_INCREMENT,
  `venue_id` INT NOT NULL,
  `title` VARCHAR(200) NOT NULL,
  `event_type` VARCHAR(50) NOT NULL DEFAULT 'Концерт',
  `start_datetime` DATETIME NOT NULL,
  `end_datetime` DATETIME NOT NULL,
  `age_restriction` INT NOT NULL DEFAULT 0,
  `description` TEXT NULL DEFAULT NULL,
  PRIMARY KEY (`event_id`),
  CONSTRAINT `fk_events_venue`
    FOREIGN KEY (`venue_id`)
    REFERENCES `venues` (`venue_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS `event_artists` (
  `event_id` INT NOT NULL,
  `artist_id` INT NOT NULL,
  `performance_time` TIME NULL DEFAULT NULL,
  `is_headliner` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`event_id`, `artist_id`),
  CONSTRAINT `fk_ea_event`
    FOREIGN KEY (`event_id`)
    REFERENCES `events` (`event_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_ea_artist`
    FOREIGN KEY (`artist_id`)
    REFERENCES `artists` (`artist_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS `seats` (
  `seat_id` INT NOT NULL AUTO_INCREMENT,
  `venue_id` INT NOT NULL,
  `sector_name` VARCHAR(50) NOT NULL,
  `row_num` INT NULL DEFAULT NULL,
  `seat_number` INT NULL DEFAULT NULL,
  PRIMARY KEY (`seat_id`),
  CONSTRAINT `fk_seats_venue`
    FOREIGN KEY (`venue_id`)
    REFERENCES `venues` (`venue_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `uq_seat_location`
    UNIQUE (`venue_id`, `sector_name`, `row_num`, `seat_number`)
);

CREATE TABLE IF NOT EXISTS `tickets` (
  `ticket_id` INT NOT NULL AUTO_INCREMENT,
  `event_id` INT NOT NULL,
  `seat_id` INT NOT NULL,
  `price` DECIMAL(10,2) NOT NULL,
  `status` ENUM('AVAILABLE', 'RESERVED', 'SOLD') NOT NULL DEFAULT 'AVAILABLE',
  `barcode` VARCHAR(64) NOT NULL,
  PRIMARY KEY (`ticket_id`),
  CONSTRAINT `uq_ticket_barcode` UNIQUE (`barcode`),
  CONSTRAINT `uq_event_seat` UNIQUE (`event_id`, `seat_id`),
  CONSTRAINT `fk_tickets_event`
    FOREIGN KEY (`event_id`)
    REFERENCES `events` (`event_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_tickets_seat`
    FOREIGN KEY (`seat_id`)
    REFERENCES `seats` (`seat_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS `customers` (
  `customer_id` INT NOT NULL AUTO_INCREMENT,
  `first_name` VARCHAR(50) NOT NULL,
  `last_name` VARCHAR(50) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `phone` VARCHAR(25) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`customer_id`),
  CONSTRAINT `uq_customer_email` UNIQUE (`email`)
);

CREATE TABLE IF NOT EXISTS `orders` (
  `order_id` INT NOT NULL AUTO_INCREMENT,
  `customer_id` INT NOT NULL,
  `order_date` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `delivery_method` ENUM('ELECTRONIC', 'COURIER', 'NOVA_POSHTA') NOT NULL DEFAULT 'ELECTRONIC',
  `delivery_cost` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `delivery_address` VARCHAR(255) NULL DEFAULT NULL,
  `total_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `order_status` ENUM('PENDING', 'PAID', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
  PRIMARY KEY (`order_id`),
  CONSTRAINT `fk_orders_customer`
    FOREIGN KEY (`customer_id`)
    REFERENCES `customers` (`customer_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS `order_items` (
  `order_item_id` INT NOT NULL AUTO_INCREMENT,
  `order_id` INT NOT NULL,
  `ticket_id` INT NOT NULL,
  `unit_price` DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (`order_item_id`),
  CONSTRAINT `uq_order_item_ticket` UNIQUE (`ticket_id`),
  CONSTRAINT `fk_oi_order`
    FOREIGN KEY (`order_id`)
    REFERENCES `orders` (`order_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_oi_ticket`
    FOREIGN KEY (`ticket_id`)
    REFERENCES `tickets` (`ticket_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS `payments` (
  `payment_id` INT NOT NULL AUTO_INCREMENT,
  `order_id` INT NOT NULL,
  `payment_date` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `amount` DECIMAL(10,2) NOT NULL,
  `payment_method` ENUM('CARD', 'APPLE_PAY', 'GOOGLE_PAY', 'PRIVAT24') NOT NULL,
  `payment_status` ENUM('SUCCESS', 'FAILED', 'PENDING') NOT NULL DEFAULT 'PENDING',
  `transaction_reference` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`payment_id`),
  CONSTRAINT `uq_payment_reference` UNIQUE (`transaction_reference`),
  CONSTRAINT `fk_payments_order`
    FOREIGN KEY (`order_id`)
    REFERENCES `orders` (`order_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE INDEX `idx_events_start_datetime` 
  ON `events` (`start_datetime` ASC);

CREATE INDEX `idx_tickets_event_status` 
  ON `tickets` (`event_id` ASC, `status` ASC);

CREATE INDEX `idx_orders_customer_date` 
  ON `orders` (`customer_id` ASC, `order_date` DESC);

CREATE INDEX `idx_venues_city` 
  ON `venues` (`city` ASC);

INSERT INTO `venues` (`venue_id`, `name`, `city`, `address`, `capacity`, `contact_phone`) VALUES
(1, 'НСК "Олімпійський"', 'Київ', 'вул. Велика Васильківська, 55', 70000, '+380445906696'),
(2, 'Палац Спорту', 'Київ', 'Спортивна площа, 1', 10000, '+380442467405'),
(3, 'Stereo Plaza', 'Київ', 'просп. Валерія Лобановського, 119', 6000, '+380442228040'),
(4, 'Malevich Concert Arena', 'Львів', 'просп. В''ячеслава Чорновола, 2', 1400, '+380978107000'),
(5, 'Львівська національна опера', 'Львів', 'просп. Свободи, 28', 1000, '+380322356586'),
(6, '!FESTrepublic', 'Львів', 'вул. Старознесенська, 24-26', 3000, '+380673107386'),
(7, 'Одеська національна опера', 'Одеса', 'пров. Чайковського, 1', 1600, '+380487801509'),
(8, 'Зелений театр', 'Одеса', 'парк ім. Т. Г. Шевченка', 2000, '+380487968635'),
(9, 'Палац Студентів ДНУ', 'Дніпро', 'пл. Шевченка, 1', 1200, '+380567448232'),
(10, 'ККЗ "Україна"', 'Харків', 'вул. Сумська, 35', 1780, '+380577050821');

INSERT INTO `artists` (`artist_id`, `name`, `genre`, `country`, `description`) VALUES
(1, 'Океан Ельзи', 'Рок', 'Україна', 'Культовий український рок-гурт на чолі зі Святославом Вакарчуком'),
(2, 'The Hardkiss', 'Прогресив-поп / Рок', 'Україна', 'Популярний український рок-гурт Юлії Саніної'),
(3, 'Антитіла', 'Поп-рок', 'Україна', 'Відомий український поп-рок гурт Тараса Тополі'),
(4, 'Kalush Orchestra', 'Фолк-хіп-хоп', 'Україна', 'Переможці пісенного конкурсу Євробачення-2022'),
(5, 'Бумбокс', 'Фанк / Хіп-хоп / Рок', 'Україна', 'Український фанк-рок гурт Андрія Хливнюка'),
(6, 'Жадан і Собаки', 'Рок / Ска-панк', 'Україна', 'Харківський ска-панк гурт Сергія Жадана'),
(7, 'Jamala', 'Соул / Джаз / Поп', 'Україна', 'Переможниця Євробачення-2016, народна артистка України'),
(8, 'Jerry Heil', 'Інді-поп', 'Україна', 'Українська співачка, авторка пісень та фіналістка Євробачення-2024'),
(9, 'Без Обмежень', 'Рок', 'Україна', 'Український рок-гурт Сергія Танчинця'),
(10, 'Один в каное', 'Інді-поп', 'Україна', 'Львівський інді-гурт із виразним акустичним звучанням');

INSERT INTO `customers` (`customer_id`, `first_name`, `last_name`, `email`, `phone`, `created_at`) VALUES
(1, 'Маркіян', 'Пирч', 'markiian.pyrch@gmail.com', '+380671112233', '2026-09-01 10:00:00'),
(2, 'Олена', 'Коваленко', 'o.kovalenko@ukr.net', '+380502223344', '2026-09-02 11:15:00'),
(3, 'Іван', 'Шевченко', 'i.shevchenko@gmail.com', '+380933334455', '2026-09-03 12:30:00'),
(4, 'Надія', 'Бондар', 'nadiya.bondar@meta.ua', '+380674445566', '2026-09-05 14:00:00'),
(5, 'Андрій', 'Мельник', 'andriy.melnyk@gmail.com', '+380955556677', '2026-09-06 15:20:00'),
(6, 'Софія', 'Ткачук', 's.tkachuk@ukr.net', '+380636667788', '2026-09-08 16:40:00'),
(7, 'Максим', 'Кравченко', 'm.kravchenko@gmail.com', '+380977778899', '2026-09-10 17:50:00'),
(8, 'Юлія', 'Бойко', 'yulia.boyko@icloud.com', '+380998889900', '2026-09-12 18:10:00'),
(9, 'Денис', 'Поліщук', 'denys.polishchuk@gmail.com', '+380689990011', '2026-09-15 19:00:00'),
(10, 'Вікторія', 'Лисенко', 'v.lysenko@ukr.net', '+380930001122', '2026-09-18 20:30:00');

INSERT INTO `seats` (`seat_id`, `venue_id`, `sector_name`, `row_num`, `seat_number`) VALUES
(1, 2, 'Партер', 1, 1),
(2, 2, 'Партер', 1, 2),
(3, 2, 'Партер', 2, 1),
(4, 2, 'Сектор А', 5, 10),
(5, 2, 'Фан-зона 1', NULL, NULL),
(6, 3, 'Фан-зона', NULL, NULL),
(7, 3, 'VIP-балкон', 1, 5),
(8, 4, 'Фан-зона', NULL, NULL),
(9, 4, 'VIP-стіл', 2, 4),
(10, 5, 'Партер', 3, 12),
(11, 5, 'Партер', 3, 13),
(12, 5, 'Бельєтаж', 1, 7),
(13, 6, 'Головний зал', NULL, NULL),
(14, 7, 'Ложа бенуару', 1, 2),
(15, 8, 'Амфітеатр', 4, 15);

INSERT INTO `events` (`event_id`, `venue_id`, `title`, `event_type`, `start_datetime`, `end_datetime`, `age_restriction`, `description`) VALUES
(1, 2, 'Океан Ельзи: Великий сольний концерт', 'Концерт', '2026-11-15 19:00:00', '2026-11-15 22:30:00', 0, 'Благодійний стадіонний концерт на підтримку ЗСУ'),
(2, 3, 'The Hardkiss: Нове шоу "Залізна ластівка"', 'Концерт', '2026-11-20 20:00:00', '2026-11-20 23:00:00', 12, 'Презентація нового альбому та світлове рок-шоу'),
(3, 4, 'Антитіла: Stand By Ukraine Tour', 'Концерт', '2026-11-25 19:30:00', '2026-11-25 22:00:00', 6, 'Великий концерт гурту Антитіла у Львові'),
(4, 6, 'Kalush Orchestra: Етно-рейв', 'Фестиваль', '2026-12-05 18:00:00', '2026-12-05 23:00:00', 16, 'Фестиваль сучасної етнічної та хіп-хоп музики'),
(5, 5, 'Jamala: Симфонічний вечір у Львівській опері', 'Концерт', '2026-12-10 19:00:00', '2026-12-10 21:30:00', 0, 'Авторська програма Джамали у супроводі симфонічного оркестру'),
(6, 2, 'Бумбокс: Дронопад Tour', 'Концерт', '2026-12-18 19:00:00', '2026-12-18 22:00:00', 14, 'Великий благодійний збір та концерт гурту Бумбокс'),
(7, 4, 'Жадан і Собаки: Рок-дебош', 'Концерт', '2026-12-22 20:00:00', '2026-12-22 23:00:00', 18, 'Енергійний панк-рок концерт Сергія Жадана'),
(8, 5, 'Один в каное: Акустичний різдвяний вечір', 'Концерт', '2027-01-08 19:00:00', '2027-01-08 21:30:00', 0, 'Затишний камерний акустичний концерт'),
(9, 7, 'Без Обмежень: Разом до перемоги', 'Концерт', '2027-01-15 19:00:00', '2027-01-15 21:45:00', 0, 'Масштабний сольний виступ гурту в Одесі'),
(10, 8, 'Jerry Heil: Вечір української мелодії', 'Концерт', '2027-01-22 19:00:00', '2027-01-22 21:30:00', 6, 'Сольний концерт Джеррі Хейл на морському узбережжі');

INSERT INTO `event_artists` (`event_id`, `artist_id`, `performance_time`, `is_headliner`) VALUES
(1, 1, '19:30:00', 1),
(1, 8, '19:00:00', 0),
(2, 2, '20:00:00', 1),
(3, 3, '19:30:00', 1),
(4, 4, '19:00:00', 1),
(4, 8, '20:30:00', 0),
(5, 7, '19:00:00', 1),
(6, 5, '19:00:00', 1),
(7, 6, '20:00:00', 1),
(8, 10, '19:00:00', 1),
(9, 9, '19:00:00', 1),
(10, 8, '19:00:00', 1);

INSERT INTO `tickets` (`ticket_id`, `event_id`, `seat_id`, `price`, `status`, `barcode`) VALUES
(1, 1, 1, 1200.00, 'SOLD', 'TCK-OE-2026-001'),
(2, 1, 2, 1200.00, 'SOLD', 'TCK-OE-2026-002'),
(3, 1, 3, 1100.00, 'SOLD', 'TCK-OE-2026-003'),
(4, 1, 4, 850.00, 'AVAILABLE', 'TCK-OE-2026-004'),
(5, 1, 5, 600.00, 'AVAILABLE', 'TCK-OE-2026-005'),
(6, 2, 6, 750.00, 'SOLD', 'TCK-HK-2026-001'),
(7, 2, 7, 1800.00, 'SOLD', 'TCK-HK-2026-002'),
(8, 3, 8, 700.00, 'SOLD', 'TCK-AT-2026-001'),
(9, 3, 9, 2200.00, 'SOLD', 'TCK-AT-2026-002'),
(10, 5, 10, 1500.00, 'SOLD', 'TCK-JM-2026-001'),
(11, 5, 11, 1500.00, 'SOLD', 'TCK-JM-2026-002'),
(12, 5, 12, 950.00, 'RESERVED', 'TCK-JM-2026-003'),
(13, 6, 13, 800.00, 'SOLD', 'TCK-BB-2026-001'),
(14, 7, 14, 1300.00, 'AVAILABLE', 'TCK-JS-2026-001'),
(15, 8, 15, 650.00, 'AVAILABLE', 'TCK-OC-2026-001');

INSERT INTO `orders` (`order_id`, `customer_id`, `order_date`, `delivery_method`, `delivery_cost`, `delivery_address`, `total_amount`, `order_status`) VALUES
(1, 1, '2026-10-15 14:20:00', 'ELECTRONIC', 0.00, NULL, 2400.00, 'PAID'),
(2, 2, '2026-10-16 11:05:00', 'ELECTRONIC', 0.00, NULL, 1100.00, 'PAID'),
(3, 3, '2026-10-18 16:45:00', 'COURIER', 120.00, 'м. Київ, вул. Хрещатик, 15, кв. 42', 870.00, 'PAID'),
(4, 4, '2026-10-19 09:30:00', 'NOVA_POSHTA', 80.00, 'м. Львів, Відділення №15', 1880.00, 'PAID'),
(5, 5, '2026-10-20 18:10:00', 'ELECTRONIC', 0.00, NULL, 700.00, 'PAID'),
(6, 6, '2026-10-21 12:15:00', 'ELECTRONIC', 0.00, NULL, 2200.00, 'PAID'),
(7, 7, '2026-10-22 15:50:00', 'ELECTRONIC', 0.00, NULL, 3000.00, 'PAID'),
(8, 8, '2026-10-23 20:00:00', 'ELECTRONIC', 0.00, NULL, 950.00, 'PENDING'),
(9, 9, '2026-10-24 10:40:00', 'ELECTRONIC', 0.00, NULL, 800.00, 'PAID'),
(10, 10, '2026-10-25 17:25:00', 'NOVA_POSHTA', 80.00, 'м. Одеса, Відділення №4', 1380.00, 'CANCELLED');

INSERT INTO `order_items` (`order_item_id`, `order_id`, `ticket_id`, `unit_price`) VALUES
(1, 1, 1, 1200.00),
(2, 1, 2, 1200.00),
(3, 2, 3, 1100.00),
(4, 3, 6, 750.00),
(5, 4, 7, 1800.00),
(6, 5, 8, 700.00),
(7, 6, 9, 2200.00),
(8, 7, 10, 1500.00),
(9, 7, 11, 1500.00),
(10, 8, 12, 950.00),
(11, 9, 13, 800.00);

INSERT INTO `payments` (`payment_id`, `order_id`, `payment_date`, `amount`, `payment_method`, `payment_status`, `transaction_reference`) VALUES
(1, 1, '2026-10-15 14:22:10', 2400.00, 'CARD', 'SUCCESS', 'PAY-20261015-00129'),
(2, 2, '2026-10-16 11:06:45', 1100.00, 'APPLE_PAY', 'SUCCESS', 'PAY-20261016-00431'),
(3, 3, '2026-10-18 16:47:00', 870.00, 'PRIVAT24', 'SUCCESS', 'PAY-20261018-00912'),
(4, 4, '2026-10-19 09:32:15', 1880.00, 'GOOGLE_PAY', 'SUCCESS', 'PAY-20261019-01104'),
(5, 5, '2026-10-20 18:12:00', 700.00, 'CARD', 'SUCCESS', 'PAY-20261020-01588'),
(6, 6, '2026-10-21 12:17:30', 2200.00, 'PRIVAT24', 'SUCCESS', 'PAY-20261021-02041'),
(7, 7, '2026-10-22 15:52:10', 3000.00, 'CARD', 'SUCCESS', 'PAY-20261022-02619'),
(8, 8, '2026-10-23 20:02:00', 950.00, 'CARD', 'PENDING', 'PAY-20261023-03102'),
(9, 9, '2026-10-24 10:42:20', 800.00, 'APPLE_PAY', 'SUCCESS', 'PAY-20261024-03541'),
(10, 10, '2026-10-25 17:28:00', 1380.00, 'CARD', 'FAILED', 'PAY-20261025-03998');

SET SQL_MODE = @OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS = @OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS = @OLD_UNIQUE_CHECKS;

SELECT 
    table_name AS `Таблиця`,
    table_rows AS `Приблизна к-сть рядків`,
    data_length AS `Розмір даних (байт)`
FROM information_schema.tables
WHERE table_schema = 'concert_ua_db'
ORDER BY table_name;

SELECT 'venues' AS `Таблиця`, COUNT(*) AS `К-сть записів` FROM `venues`
UNION ALL SELECT 'artists', COUNT(*) FROM `artists`
UNION ALL SELECT 'customers', COUNT(*) FROM `customers`
UNION ALL SELECT 'seats', COUNT(*) FROM `seats`
UNION ALL SELECT 'events', COUNT(*) FROM `events`
UNION ALL SELECT 'event_artists', COUNT(*) FROM `event_artists`
UNION ALL SELECT 'tickets', COUNT(*) FROM `tickets`
UNION ALL SELECT 'orders', COUNT(*) FROM `orders`
UNION ALL SELECT 'order_items', COUNT(*) FROM `order_items`
UNION ALL SELECT 'payments', COUNT(*) FROM `payments`;
