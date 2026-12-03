DROP SCHEMA IF EXISTS `concert_ua_db`;
CREATE SCHEMA IF NOT EXISTS `concert_ua_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `concert_ua_db`;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`artists` (
  `artist_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(150) NOT NULL,
  `genre` VARCHAR(100) NOT NULL,
  `country` VARCHAR(100) NOT NULL DEFAULT 'Україна',
  `description` TEXT NULL DEFAULT NULL,
  PRIMARY KEY (`artist_id`))
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`cities` (
  `city_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `region` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`city_id`))
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`customers` (
  `customer_id` INT NOT NULL AUTO_INCREMENT,
  `first_name` VARCHAR(50) NOT NULL,
  `last_name` VARCHAR(50) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `phone` VARCHAR(25) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`customer_id`),
  UNIQUE INDEX `email` (`email` ASC))
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`delivery_methods` (
  `delivery_method_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `cost` DECIMAL(10,2) NOT NULL DEFAULT '0.00',
  `description` VARCHAR(255) NULL DEFAULT NULL,
  PRIMARY KEY (`delivery_method_id`))
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`venues` (
  `venue_id` INT NOT NULL AUTO_INCREMENT,
  `city_id` INT NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `address` VARCHAR(255) NOT NULL,
  `capacity` INT NOT NULL,
  `contact_phone` VARCHAR(30) NULL DEFAULT NULL,
  PRIMARY KEY (`venue_id`),
  INDEX `fk_venues_city` (`city_id` ASC),
  CONSTRAINT `fk_venues_city`
    FOREIGN KEY (`city_id`)
    REFERENCES `concert_ua_db`.`cities` (`city_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`events` (
  `event_id` INT NOT NULL AUTO_INCREMENT,
  `venue_id` INT NOT NULL,
  `title` VARCHAR(200) NOT NULL,
  `event_type` VARCHAR(50) NOT NULL DEFAULT 'Концерт',
  `start_datetime` DATETIME NOT NULL,
  `end_datetime` DATETIME NOT NULL,
  `age_restriction` INT NOT NULL DEFAULT '0',
  `description` TEXT NULL DEFAULT NULL,
  PRIMARY KEY (`event_id`),
  INDEX `fk_events_venue` (`venue_id` ASC),
  INDEX `idx_events_start_datetime` (`start_datetime` ASC),
  CONSTRAINT `fk_events_venue`
    FOREIGN KEY (`venue_id`)
    REFERENCES `concert_ua_db`.`venues` (`venue_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`event_artists` (
  `event_id` INT NOT NULL,
  `artist_id` INT NOT NULL,
  `performance_time` TIME NULL DEFAULT NULL,
  `is_headliner` TINYINT(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`event_id`, `artist_id`),
  INDEX `fk_ea_artist` (`artist_id` ASC),
  CONSTRAINT `fk_ea_artist`
    FOREIGN KEY (`artist_id`)
    REFERENCES `concert_ua_db`.`artists` (`artist_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `fk_ea_event`
    FOREIGN KEY (`event_id`)
    REFERENCES `concert_ua_db`.`events` (`event_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`orders` (
  `order_id` INT NOT NULL AUTO_INCREMENT,
  `customer_id` INT NOT NULL,
  `delivery_method_id` INT NOT NULL,
  `order_date` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `delivery_address` VARCHAR(255) NULL DEFAULT NULL,
  `total_amount` DECIMAL(10,2) NOT NULL DEFAULT '0.00',
  `order_status` ENUM('PENDING', 'PAID', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
  PRIMARY KEY (`order_id`),
  INDEX `fk_orders_delivery` (`delivery_method_id` ASC),
  INDEX `idx_orders_customer_date` (`customer_id` ASC, `order_date` ASC),
  CONSTRAINT `fk_orders_customer`
    FOREIGN KEY (`customer_id`)
    REFERENCES `concert_ua_db`.`customers` (`customer_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `fk_orders_delivery`
    FOREIGN KEY (`delivery_method_id`)
    REFERENCES `concert_ua_db`.`delivery_methods` (`delivery_method_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`seat_sectors` (
  `sector_id` INT NOT NULL AUTO_INCREMENT,
  `venue_id` INT NOT NULL,
  `sector_name` VARCHAR(50) NOT NULL,
  `sector_type` ENUM('FAN_ZONE', 'SEATED', 'VIP_BOX') NOT NULL DEFAULT 'SEATED',
  PRIMARY KEY (`sector_id`),
  INDEX `fk_sectors_venue` (`venue_id` ASC),
  CONSTRAINT `fk_sectors_venue`
    FOREIGN KEY (`venue_id`)
    REFERENCES `concert_ua_db`.`venues` (`venue_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`seats` (
  `seat_id` INT NOT NULL AUTO_INCREMENT,
  `sector_id` INT NOT NULL,
  `row_num` INT NULL DEFAULT NULL,
  `seat_number` INT NULL DEFAULT NULL,
  PRIMARY KEY (`seat_id`),
  INDEX `idx_seats_sector` (`sector_id` ASC),
  CONSTRAINT `fk_seats_sector`
    FOREIGN KEY (`sector_id`)
    REFERENCES `concert_ua_db`.`seat_sectors` (`sector_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`tickets` (
  `ticket_id` INT NOT NULL AUTO_INCREMENT,
  `event_id` INT NOT NULL,
  `seat_id` INT NOT NULL,
  `price` DECIMAL(10,2) NOT NULL,
  `status` ENUM('AVAILABLE', 'RESERVED', 'SOLD') NOT NULL DEFAULT 'AVAILABLE',
  `barcode` VARCHAR(64) NOT NULL,
  PRIMARY KEY (`ticket_id`),
  UNIQUE INDEX `barcode` (`barcode` ASC),
  INDEX `fk_tickets_seat` (`seat_id` ASC),
  INDEX `idx_tickets_event_status` (`event_id` ASC, `status` ASC),
  CONSTRAINT `fk_tickets_event`
    FOREIGN KEY (`event_id`)
    REFERENCES `concert_ua_db`.`events` (`event_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_tickets_seat`
    FOREIGN KEY (`seat_id`)
    REFERENCES `concert_ua_db`.`seats` (`seat_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`order_items` (
  `order_item_id` INT NOT NULL AUTO_INCREMENT,
  `order_id` INT NOT NULL,
  `ticket_id` INT NOT NULL,
  `unit_price` DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (`order_item_id`),
  UNIQUE INDEX `ticket_id` (`ticket_id` ASC),
  INDEX `fk_oi_order` (`order_id` ASC),
  CONSTRAINT `fk_oi_order`
    FOREIGN KEY (`order_id`)
    REFERENCES `concert_ua_db`.`orders` (`order_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_oi_ticket`
    FOREIGN KEY (`ticket_id`)
    REFERENCES `concert_ua_db`.`tickets` (`ticket_id`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE)
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`payments` (
  `payment_id` INT NOT NULL AUTO_INCREMENT,
  `order_id` INT NOT NULL,
  `payment_date` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `amount` DECIMAL(10,2) NOT NULL,
  `payment_method` ENUM('CARD', 'APPLE_PAY', 'GOOGLE_PAY', 'PRIVAT24') NOT NULL,
  `payment_status` ENUM('SUCCESS', 'FAILED', 'PENDING') NOT NULL DEFAULT 'PENDING',
  `transaction_reference` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`payment_id`),
  UNIQUE INDEX `transaction_reference` (`transaction_reference` ASC),
  INDEX `fk_payments_order` (`order_id` ASC),
  CONSTRAINT `fk_payments_order`
    FOREIGN KEY (`order_id`)
    REFERENCES `concert_ua_db`.`orders` (`order_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `concert_ua_db`.`transfers` (
  `transfer_id` INT NOT NULL AUTO_INCREMENT,
  `event_id` INT NOT NULL,
  `transport_type` ENUM('TRAIN', 'BUS', 'FLIGHT') NOT NULL,
  `carrier_name` VARCHAR(100) NOT NULL,
  `departure_city` VARCHAR(100) NOT NULL,
  `arrival_city` VARCHAR(100) NOT NULL,
  `departure_datetime` DATETIME NOT NULL,
  `arrival_datetime` DATETIME NOT NULL,
  `price` DECIMAL(10,2) NOT NULL,
  `available_seats` INT NOT NULL DEFAULT '50',
  PRIMARY KEY (`transfer_id`),
  INDEX `fk_transfers_event` (`event_id` ASC),
  CONSTRAINT `fk_transfers_event`
    FOREIGN KEY (`event_id`)
    REFERENCES `concert_ua_db`.`events` (`event_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
AUTO_INCREMENT = 1
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_unicode_ci;

INSERT INTO `concert_ua_db`.`cities` (`city_id`, `name`, `region`) VALUES
(1, 'Київ', 'Київська область'),
(2, 'Львів', 'Львівська область'),
(3, 'Одеса', 'Одеська область'),
(4, 'Харків', 'Харківська область'),
(5, 'Дніпро', 'Дніпропетровська область');

INSERT INTO `concert_ua_db`.`venues` (`venue_id`, `city_id`, `name`, `address`, `capacity`, `contact_phone`) VALUES
(1, 1, 'НСК Олімпійський', 'вул. Велика Васильківська, 55', 70050, '+380445906780'),
(2, 1, 'Палац Спорту', 'Спортивна площа, 1', 10000, '+380442876611'),
(3, 2, '!FESTrepublic', 'вул. Старознесенська, 24-26', 3000, '+380673107386'),
(4, 2, 'Львівська національна опера', 'просп. Свободи, 28', 1000, '+380322356586'),
(5, 3, 'Театр Музкомедії', 'вул. Пантелеймонівська, 3', 1300, '+380487250924');

INSERT INTO `concert_ua_db`.`seat_sectors` (`sector_id`, `venue_id`, `sector_name`, `sector_type`) VALUES
(1, 2, 'Фан-зона 1', 'FAN_ZONE'),
(2, 2, 'Фан-зона 2', 'FAN_ZONE'),
(3, 2, 'Сектор А (Партер)', 'SEATED'),
(4, 2, 'VIP Ложа', 'VIP_BOX'),
(5, 3, 'Main Stage Fan', 'FAN_ZONE'),
(6, 4, 'Партер', 'SEATED'),
(7, 4, 'Балкон 1', 'SEATED'),
(8, 4, 'Царська ложа', 'VIP_BOX'),
(9, 1, 'Сектор Трибуна B', 'SEATED');

INSERT INTO `concert_ua_db`.`seats` (`seat_id`, `sector_id`, `row_num`, `seat_number`) VALUES
(1, 1, NULL, NULL),
(2, 1, NULL, NULL),
(3, 2, NULL, NULL),
(4, 3, 1, 1),
(5, 3, 1, 2),
(6, 3, 2, 10),
(7, 4, 1, 1),
(8, 5, NULL, NULL),
(9, 6, 1, 5),
(10, 6, 1, 6),
(11, 1, NULL, NULL),
(12, 1, NULL, NULL),
(13, 1, NULL, NULL),
(14, 1, NULL, NULL),
(15, 1, NULL, NULL),
(16, 1, NULL, NULL),
(17, 1, NULL, NULL),
(18, 1, NULL, NULL),
(19, 9, 5, 12),
(20, 9, 5, 13);

INSERT INTO `concert_ua_db`.`artists` (`artist_id`, `name`, `genre`, `country`, `description`) VALUES
(1, 'Океан Ельзи', 'Rock / Pop-rock', 'Україна', 'Культовий український рок-гурт на чолі зі Святославом Вакарчуком.'),
(2, 'Бумбокс', 'Funk / Hip-hop / Rock', 'Україна', 'Відомий український гурт, заснований Андрієм Хливнюком.'),
(3, 'THE HARDKISS', 'Progressive Pop / Rock', 'Україна', 'Англо- та україномовний альтернативний рок-гурт.'),
(4, 'Dakhabrakha', 'Ethno-chaos / Folk', 'Україна', 'Автентичний етно-гурт із світовим визнанням.'),
(5, 'Imagine Dragons', 'Pop Rock / Indie Rock', 'США', 'Американський поп-рок гурт з Лас-Вегаса.'),
(10, 'Антитіла', 'Pop-rock', 'Україна', 'Популярний український поп-рок гурт Тараса Тополі.');

INSERT INTO `concert_ua_db`.`events` (`event_id`, `venue_id`, `title`, `event_type`, `start_datetime`, `end_datetime`, `age_restriction`, `description`) VALUES
(1, 2, 'Океан Ельзи - Великий концерт', 'Концерт', '2026-11-20 19:00:00', '2026-11-20 22:00:00', 0, 'Благодійний стадіонний концерт до річниці заснування гурту.'),
(2, 2, 'THE HARDKISS: Залізна Ластівка Tour', 'Концерт', '2026-11-25 19:30:00', '2026-11-25 22:30:00', 12, 'Потужне рок-шоу з унікальними світловими ефектами.'),
(3, 3, 'Бумбокс - Дронопад Акустика', 'Концерт', '2026-12-05 18:30:00', '2026-12-05 21:30:00', 16, 'Камерний благодійний виступ гурту Бумбокс у Львові.'),
(4, 4, 'Вечір симфонічної музики та опери', 'Вистава', '2026-12-12 18:00:00', '2026-12-12 21:00:00', 6, 'Класична опера за участі запрошених солістів.'),
(5, 1, 'Atlas United Festival 2027 Pre-Party', 'Фестиваль', '2027-01-15 17:00:00', '2027-01-15 23:59:00', 16, 'Зимовий міні-фестиваль сучасної української сцени.'),
(6, 1, 'Фінал благодійного футбольного турніру', 'Спортивна подія', '2026-11-28 16:00:00', '2026-11-28 19:00:00', 0, 'Матч зірок українського спорту на підтримку ЗСУ.'),
(7, 2, 'Антитіла - Спеціальний виступ MLNL', 'Концерт', '2026-12-15 19:00:00', '2026-12-15 22:00:00', 0, 'Спеціальний концерт гурту Антитіла у столиці.');

INSERT INTO `concert_ua_db`.`event_artists` (`event_id`, `artist_id`, `performance_time`, `is_headliner`) VALUES
(1, 1, '19:30:00', 1),
(2, 3, '20:00:00', 1),
(3, 2, '19:00:00', 1),
(4, 4, '18:30:00', 1),
(5, 1, '22:00:00', 1),
(5, 3, '20:30:00', 0),
(7, 10, '19:30:00', 1);

INSERT INTO `concert_ua_db`.`customers` (`customer_id`, `first_name`, `last_name`, `email`, `phone`, `created_at`) VALUES
(1, 'Олександр', 'Коваленко', 'o.kovalenko@gmail.com', '+380671112233', '2026-09-01 10:15:00'),
(2, 'Марія', 'Шевченко', 'maria.shevchenko@ukr.net', '+380502223344', '2026-09-05 14:20:00'),
(3, 'Дмитро', 'Мельник', 'dmitro.melnyk@gmail.com', '+380933334455', '2026-09-10 18:45:00'),
(4, 'Олена', 'Бойко', 'olena.boyko@yahoo.com', '+380684445566', '2026-09-15 12:00:00'),
(5, 'Маркіян', 'Пирч', 'markiian.pyrch@lpnu.ua', '+380975556677', '2026-09-20 09:30:00'),
(6, 'Андрій', 'Савчук', 'a.savchuk@gmail.com', '+380981234567', '2026-09-21 11:00:00'),
(7, 'Ірина', 'Кравченко', 'i.kravch@gmail.com', '+380951234567', '2026-09-22 14:10:00');

INSERT INTO `concert_ua_db`.`delivery_methods` (`delivery_method_id`, `name`, `cost`, `description`) VALUES
(1, 'Електронний квиток (E-ticket / Email, Apple Wallet)', 0.00, 'Миттєва відправка PDF-квитка на електронну пошту'),
(2, 'Нова Пошта (відділення або поштомат)', 75.00, 'Фірмовий брендований паперовий квиток із захисною голограмою'),
(3, 'Кур''єрська доставка Нова Пошта', 110.00, 'Доставка квитка кур''єром за адресою клієнта'),
(4, 'Самовивіз з центральної каси concert.ua', 0.00, 'Отримання роздрукованого квитка в касі перед подією'),
(5, 'Укрпошта Експрес', 45.00, 'Доставка у будь-який куточок України за 2-4 дні');

INSERT INTO `concert_ua_db`.`tickets` (`ticket_id`, `event_id`, `seat_id`, `price`, `status`, `barcode`) VALUES
(1, 1, 1, 850.00, 'SOLD', 'TICK-2026-0001-OE-FAN1'),
(2, 1, 2, 850.00, 'SOLD', 'TICK-2026-0002-OE-FAN1'),
(3, 1, 4, 1500.00, 'SOLD', 'TICK-2026-0003-OE-PARTER1'),
(4, 1, 5, 1500.00, 'SOLD', 'TICK-2026-0004-OE-PARTER2'),
(5, 2, 1, 950.00, 'SOLD', 'TICK-2026-0005-TH-FAN1'),
(6, 2, 7, 3000.00, 'RESERVED', 'TICK-2026-0006-TH-VIP1'),
(7, 3, 8, 700.00, 'SOLD', 'TICK-2026-0007-BB-LVIV1'),
(8, 4, 9, 600.00, 'SOLD', 'TICK-2026-0008-OP-PARTER5'),
(9, 4, 10, 600.00, 'AVAILABLE', 'TICK-2026-0009-OP-PARTER6'),
(10, 5, 1, 1200.00, 'AVAILABLE', 'TICK-2026-0010-ATLAS-F1'),
(11, 7, 1, 900.00, 'AVAILABLE', 'TICK-2026-0011-ANT-F1'),
(12, 7, 2, 900.00, 'AVAILABLE', 'TICK-2026-0012-ANT-F2'),
(13, 7, 3, 900.00, 'SOLD', 'TICK-2026-0013-ANT-F3'),
(14, 6, 19, 450.00, 'SOLD', 'TICK-2026-0014-SPORT-1'),
(15, 6, 20, 450.00, 'SOLD', 'TICK-2026-0015-SPORT-2'),
(16, 1, 11, 850.00, 'SOLD', 'TICK-2026-0016-OE-11'),
(17, 1, 12, 850.00, 'SOLD', 'TICK-2026-0017-OE-12'),
(18, 1, 13, 850.00, 'SOLD', 'TICK-2026-0018-OE-13'),
(19, 1, 14, 850.00, 'SOLD', 'TICK-2026-0019-OE-14'),
(20, 1, 15, 850.00, 'SOLD', 'TICK-2026-0020-OE-15'),
(21, 1, 16, 850.00, 'SOLD', 'TICK-2026-0021-OE-16'),
(22, 1, 17, 850.00, 'SOLD', 'TICK-2026-0022-OE-17'),
(23, 1, 18, 850.00, 'SOLD', 'TICK-2026-0023-OE-18'),
(24, 2, 11, 950.00, 'AVAILABLE', 'TICK-2026-0024-TH-11'),
(25, 2, 12, 950.00, 'AVAILABLE', 'TICK-2026-0025-TH-12'),
(26, 2, 13, 950.00, 'AVAILABLE', 'TICK-2026-0026-TH-13'),
(27, 2, 14, 950.00, 'AVAILABLE', 'TICK-2026-0027-TH-14'),
(28, 2, 15, 950.00, 'AVAILABLE', 'TICK-2026-0028-TH-15'),
(29, 2, 16, 950.00, 'AVAILABLE', 'TICK-2026-0029-TH-16'),
(30, 2, 17, 950.00, 'AVAILABLE', 'TICK-2026-0030-TH-17');

INSERT INTO `concert_ua_db`.`orders` (`order_id`, `customer_id`, `delivery_method_id`, `order_date`, `delivery_address`, `total_amount`, `order_status`) VALUES
(1, 1, 1, '2026-09-25 11:20:00', NULL, 850.00, 'PAID'),
(2, 2, 2, '2026-09-26 15:40:00', 'м. Київ, відділення Нової Пошти №12', 925.00, 'PAID'),
(3, 3, 1, '2026-09-27 19:10:00', NULL, 1500.00, 'PAID'),
(4, 4, 1, '2026-09-28 14:05:00', NULL, 700.00, 'PAID'),
(5, 5, 3, '2026-09-29 16:30:00', 'м. Львів, вул. Бандери, 12, кв. 4', 710.00, 'PAID'),
(6, 6, 1, '2026-09-29 18:00:00', NULL, 900.00, 'PAID'),
(7, 7, 2, '2026-09-30 10:15:00', 'м. Київ, вул. Хрещатик, 1', 525.00, 'PAID'),
(8, 1, 1, '2026-09-30 12:00:00', NULL, 6800.00, 'PAID');

INSERT INTO `concert_ua_db`.`order_items` (`order_item_id`, `order_id`, `ticket_id`, `unit_price`) VALUES
(1, 1, 1, 850.00),
(2, 2, 2, 850.00),
(3, 3, 3, 1500.00),
(4, 4, 7, 700.00),
(5, 5, 8, 600.00),
(6, 6, 13, 900.00),
(7, 7, 14, 450.00),
(8, 8, 16, 850.00),
(9, 8, 17, 850.00),
(10, 8, 18, 850.00),
(11, 8, 19, 850.00),
(12, 8, 20, 850.00),
(13, 8, 21, 850.00),
(14, 8, 22, 850.00),
(15, 8, 23, 850.00);

INSERT INTO `concert_ua_db`.`payments` (`payment_id`, `order_id`, `payment_date`, `amount`, `payment_method`, `payment_status`, `transaction_reference`) VALUES
(1, 1, '2026-09-25 11:22:15', 850.00, 'APPLE_PAY', 'SUCCESS', 'TXN-PAY-20260925-001-APL'),
(2, 2, '2026-09-26 15:42:30', 925.00, 'CARD', 'SUCCESS', 'TXN-PAY-20260926-002-CRD'),
(3, 3, '2026-09-27 19:12:05', 1500.00, 'PRIVAT24', 'SUCCESS', 'TXN-PAY-20260927-003-P24'),
(4, 4, '2026-09-28 14:06:50', 700.00, 'GOOGLE_PAY', 'SUCCESS', 'TXN-PAY-20260928-004-GPY'),
(5, 5, '2026-09-29 16:32:10', 710.00, 'CARD', 'SUCCESS', 'TXN-PAY-20260929-005-CRD'),
(6, 6, '2026-09-29 18:02:00', 900.00, 'CARD', 'SUCCESS', 'TXN-PAY-20260929-006-CRD'),
(7, 7, '2026-09-30 10:16:00', 525.00, 'APPLE_PAY', 'SUCCESS', 'TXN-PAY-20260930-007-APL'),
(8, 8, '2026-09-30 12:05:00', 6800.00, 'CARD', 'SUCCESS', 'TXN-PAY-20260930-008-CRD');

INSERT INTO `concert_ua_db`.`transfers` (`transfer_id`, `event_id`, `transport_type`, `carrier_name`, `departure_city`, `arrival_city`, `departure_datetime`, `arrival_datetime`, `price`, `available_seats`) VALUES
(1, 1, 'TRAIN', 'Укрзалізниця (Інтерсіті+ 705К)', 'Львів', 'Київ', '2026-11-20 06:10:00', '2026-11-20 12:45:00', 580.00, 42),
(2, 1, 'BUS', 'Autolux Express', 'Одеса', 'Київ', '2026-11-20 07:00:00', '2026-11-20 13:30:00', 450.00, 28),
(3, 3, 'TRAIN', 'Укрзалізниця (Інтерсіті+ 743Л)', 'Київ', 'Львів', '2026-12-05 06:30:00', '2026-12-05 12:50:00', 550.00, 35),
(4, 5, 'BUS', 'Gunsel Lines', 'Дніпро', 'Київ', '2027-01-15 08:00:00', '2027-01-15 14:00:00', 520.00, 19),
(5, 1, 'TRAIN', 'Укрзалізниця (Нічний експрес 012О)', 'Харків', 'Київ', '2026-11-19 23:15:00', '2026-11-20 06:30:00', 490.00, 50);
