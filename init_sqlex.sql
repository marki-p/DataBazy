DROP DATABASE IF EXISTS sqlex_db;
CREATE DATABASE sqlex_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sqlex_db;

CREATE TABLE Classes (
    class VARCHAR(50) PRIMARY KEY,
    type VARCHAR(2) NOT NULL,
    country VARCHAR(20) NOT NULL,
    numGuns TINYINT,
    bore REAL,
    displacement INT
);

CREATE TABLE Ships (
    name VARCHAR(50) PRIMARY KEY,
    class VARCHAR(50) NOT NULL,
    launched SMALLINT,
    FOREIGN KEY (class) REFERENCES Classes(class)
);

CREATE TABLE Battles (
    name VARCHAR(20) PRIMARY KEY,
    date DATETIME NOT NULL
);

CREATE TABLE Outcomes (
    ship VARCHAR(50) NOT NULL,
    battle VARCHAR(20) NOT NULL,
    result VARCHAR(10) NOT NULL,
    PRIMARY KEY (ship, battle),
    FOREIGN KEY (battle) REFERENCES Battles(name)
);

INSERT INTO Classes VALUES
('Bismarck', 'bb', 'Germany', 8, 15, 42000),
('Iowa', 'bb', 'USA', 9, 16, 46000),
('Kongo', 'bc', 'Japan', 8, 14, 32000),
('North Carolina', 'bb', 'USA', 9, 16, 37000),
('Renown', 'bc', 'Gt.Britain', 6, 15, 32000),
('Revenge', 'bb', 'Gt.Britain', 8, 15, 29000),
('Tennessee', 'bb', 'USA', 12, 14, 32000),
('Yamato', 'bb', 'Japan', 9, 18, 65000);

INSERT INTO Ships VALUES
('California', 'Tennessee', 1921),
('Haruna', 'Kongo', 1916),
('Hiei', 'Kongo', 1914),
('Iowa', 'Iowa', 1943),
('Kirishima', 'Kongo', 1915),
('Kongo', 'Kongo', 1913),
('Missouri', 'Iowa', 1944),
('Musashi', 'Yamato', 1942),
('New Jersey', 'Iowa', 1943),
('North Carolina', 'North Carolina', 1941),
('Ramillies', 'Revenge', 1917),
('Renown', 'Renown', 1916),
('Repulse', 'Renown', 1916),
('Resolution', 'Revenge', 1916),
('Revenge', 'Revenge', 1916),
('Royal Oak', 'Revenge', 1916),
('Royal Sovereign', 'Revenge', 1916),
('South Dakota', 'North Carolina', 1941),
('Tennessee', 'Tennessee', 1920),
('Washington', 'North Carolina', 1941),
('Wisconsin', 'Iowa', 1944),
('Yamato', 'Yamato', 1941);

INSERT INTO Battles VALUES
('#Guadalcanal', '1942-11-15 00:00:00'),
('North Atlantic', '1941-05-27 00:00:00'),
('North Cape', '1943-12-26 00:00:00'),
('Surigao Strait', '1944-10-25 00:00:00');

INSERT INTO Outcomes VALUES
('Bismarck', 'North Atlantic', 'sunk'),
('California', 'Surigao Strait', 'OK'),
('Duke of York', 'North Cape', 'OK'),
('Fuso', 'Surigao Strait', 'sunk'),
('Hood', 'North Atlantic', 'sunk'),
('King George V', 'North Atlantic', 'OK'),
('Kirishima', '#Guadalcanal', 'sunk'),
('Prince of Wales', 'North Atlantic', 'damaged'),
('Rodney', 'North Atlantic', 'OK'),
('Scharnhorst', 'North Cape', 'sunk'),
('South Dakota', '#Guadalcanal', 'damaged'),
('Tennessee', 'Surigao Strait', 'OK'),
('Washington', '#Guadalcanal', 'OK'),
('West Virginia', 'Surigao Strait', 'OK'),
('Yamashiro', 'Surigao Strait', 'sunk');

CREATE TABLE Outcome_o (
    point TINYINT NOT NULL,
    date DATETIME NOT NULL,
    `out` DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (point, date)
);

CREATE TABLE Income_o (
    point TINYINT NOT NULL,
    date DATETIME NOT NULL,
    inc DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (point, date)
);

CREATE TABLE Income (
    code INT PRIMARY KEY,
    point TINYINT NOT NULL,
    date DATETIME NOT NULL,
    inc DECIMAL(12,2) NOT NULL
);

CREATE TABLE Outcome (
    code INT PRIMARY KEY,
    point TINYINT NOT NULL,
    date DATETIME NOT NULL,
    `out` DECIMAL(12,2) NOT NULL
);

INSERT INTO Outcome_o VALUES
(1, '2001-03-14 00:00:00', 15348.00),
(1, '2001-03-24 00:00:00', 3663.00),
(1, '2001-03-26 00:00:00', 1234.00),
(1, '2001-03-28 00:00:00', 2000.00),
(2, '2001-03-22 00:00:00', 10000.00),
(2, '2001-03-29 00:00:00', 2410.00),
(2, '2001-03-30 00:00:00', 2110.00),
(3, '2001-03-14 00:00:00', 1200.00);

INSERT INTO Income_o VALUES
(1, '2001-03-22 00:00:00', 15000.00),
(1, '2001-03-23 00:00:00', 15000.00),
(1, '2001-03-24 00:00:00', 3600.00),
(2, '2001-03-22 00:00:00', 10000.00),
(2, '2001-03-24 00:00:00', 1500.00),
(3, '2001-03-14 00:00:00', 15000.00),
(3, '2001-03-15 00:00:00', 1000.00),
(1, '2001-04-14 00:00:00', 5000.00);

INSERT INTO Income VALUES
(1, 1, '2001-03-22 00:00:00', 15000.00),
(2, 1, '2001-03-23 00:00:00', 15000.00),
(3, 1, '2001-03-24 00:00:00', 3600.00),
(4, 2, '2001-03-22 00:00:00', 10000.00),
(5, 2, '2001-03-24 00:00:00', 1500.00),
(6, 3, '2001-03-13 00:00:00', 15000.00),
(7, 3, '2001-03-14 00:00:00', 1000.00);

INSERT INTO Outcome VALUES
(1, 1, '2001-03-14 00:00:00', 15348.00),
(2, 1, '2001-03-24 00:00:00', 3663.00),
(3, 1, '2001-03-26 00:00:00', 1234.00),
(4, 1, '2001-03-28 00:00:00', 2000.00),
(5, 2, '2001-03-22 00:00:00', 10000.00),
(6, 2, '2001-03-29 00:00:00', 2410.00),
(7, 2, '2001-03-30 00:00:00', 2110.00),
(8, 3, '2001-03-14 00:00:00', 1200.00);

CREATE TABLE Company (
    ID_comp INT PRIMARY KEY,
    name CHAR(10) NOT NULL
);

CREATE TABLE Trip (
    trip_no INT PRIMARY KEY,
    ID_comp INT NOT NULL,
    plane VARCHAR(10) NOT NULL,
    town_from VARCHAR(25) NOT NULL,
    town_to VARCHAR(25) NOT NULL,
    time_out DATETIME NOT NULL,
    time_in DATETIME NOT NULL,
    FOREIGN KEY (ID_comp) REFERENCES Company(ID_comp)
);

CREATE TABLE Passenger (
    ID_psg INT PRIMARY KEY,
    name CHAR(20) NOT NULL
);

CREATE TABLE Pass_in_trip (
    trip_no INT NOT NULL,
    date DATETIME NOT NULL,
    ID_psg INT NOT NULL,
    place CHAR(10) NOT NULL,
    PRIMARY KEY (trip_no, date, ID_psg),
    FOREIGN KEY (trip_no) REFERENCES Trip(trip_no),
    FOREIGN KEY (ID_psg) REFERENCES Passenger(ID_psg)
);

INSERT INTO Company VALUES
(1, 'Don_avia'),
(2, 'Aeroflot'),
(3, 'Dale_avia'),
(4, 'air_France'),
(5, 'British_AW');

INSERT INTO Trip VALUES
(1100, 4, 'Boeing', 'Rostov', 'Paris', '1900-01-01 14:30:00', '1900-01-01 17:50:00'),
(1101, 4, 'Boeing', 'Paris', 'Rostov', '1900-01-01 08:12:00', '1900-01-01 11:35:00'),
(1123, 3, 'TU-154', 'Rostov', 'Vladivostok', '1900-01-01 16:20:00', '1900-01-02 03:40:00'),
(1181, 1, 'TU-134', 'Rostov', 'Moscow', '1900-01-01 06:12:00', '1900-01-01 08:01:00');

INSERT INTO Passenger VALUES
(1, 'Bruce Willis'),
(2, 'George Clooney'),
(3, 'Kevin Costner'),
(4, 'Donald Sutherland');

INSERT INTO Pass_in_trip VALUES
(1100, '2003-04-29 00:00:00', 1, '1a'),
(1123, '2003-04-05 00:00:00', 3, '2a'),
(1123, '2003-04-08 00:00:00', 1, '4c'),
(1181, '2003-04-01 00:00:00', 4, '1a');

CREATE TABLE Product (
    maker VARCHAR(10) NOT NULL,
    model VARCHAR(50) PRIMARY KEY,
    type VARCHAR(50) NOT NULL
);

CREATE TABLE PC (
    code INT PRIMARY KEY,
    model VARCHAR(50) NOT NULL,
    speed SMALLINT NOT NULL,
    ram SMALLINT NOT NULL,
    hd REAL NOT NULL,
    cd VARCHAR(10) NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (model) REFERENCES Product(model)
);

CREATE TABLE Laptop (
    code INT PRIMARY KEY,
    model VARCHAR(50) NOT NULL,
    speed SMALLINT NOT NULL,
    ram SMALLINT NOT NULL,
    hd REAL NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    screen TINYINT NOT NULL,
    FOREIGN KEY (model) REFERENCES Product(model)
);

CREATE TABLE Printer (
    code INT PRIMARY KEY,
    model VARCHAR(50) NOT NULL,
    color CHAR(1) NOT NULL,
    type VARCHAR(10) NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (model) REFERENCES Product(model)
);

INSERT INTO Product VALUES
('A', '1232', 'PC'),
('A', '1233', 'PC'),
('A', '1298', 'Laptop'),
('A', '1401', 'Printer'),
('A', '1408', 'Printer'),
('B', '1121', 'PC'),
('B', '1750', 'Laptop'),
('C', '1321', 'Laptop'),
('D', '1288', 'Printer'),
('D', '1433', 'Printer'),
('E', '1260', 'PC'),
('E', '1434', 'Printer'),
('E', '2111', 'PC');

INSERT INTO PC VALUES
(1, '1232', 500, 64, 5.0, '12x', 600.00),
(2, '1121', 750, 128, 14.0, '40x', 850.00),
(3, '1233', 500, 64, 5.0, '12x', 600.00),
(4, '1260', 500, 32, 10.0, '12x', 350.00),
(5, '2111', 800, 128, 20.0, '50x', 950.00);

INSERT INTO Laptop VALUES
(1, '1298', 350, 32, 4.0, 700.00, 11),
(2, '1321', 500, 64, 8.0, 970.00, 12),
(3, '1750', 750, 128, 12.0, 1200.00, 14);

INSERT INTO Printer VALUES
(1, '1401', 'n', 'Matrix', 150.00),
(2, '1408', 'n', 'Matrix', 270.00),
(3, '1288', 'n', 'Laser', 400.00),
(4, '1433', 'y', 'Jet', 270.00),
(5, '1434', 'y', 'Jet', 290.00);
