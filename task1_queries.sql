USE sqlex_db;

-- пункт 1
SELECT class, type, country, numGuns, bore, displacement
FROM Classes
WHERE country = 'Japan'
ORDER BY type DESC;

-- пункт 2
SELECT point, date, `out`
FROM Outcome_o
WHERE DAY(date) = 14;

-- пункт 3
SELECT DISTINCT p.name, pit.date
FROM Passenger p
JOIN Pass_in_trip pit ON p.ID_psg = pit.ID_psg;

-- пункт 4
SELECT DISTINCT maker
FROM Product
WHERE type = 'PC'
  AND NOT maker = ANY (SELECT maker FROM Product WHERE type = 'Laptop');

-- пункт 5
SELECT DISTINCT maker
FROM Product
WHERE type = 'Laptop'
  AND maker NOT IN (SELECT maker FROM Product WHERE type = 'Printer');

-- пункт 6
SELECT DISTINCT DATE_FORMAT(date, '%d.%m.%Y') AS formatted_date
FROM Income;

-- пункт 7
SELECT DISTINCT p.maker, pr.price
FROM Product p
JOIN Printer pr ON p.model = pr.model
WHERE pr.color = 'n'
  AND pr.price = (SELECT MIN(price) FROM Printer WHERE color = 'n');

-- пункт 8
SELECT DISTINCT p.maker,
  (SELECT AVG(pc.hd)
   FROM PC pc
   JOIN Product pr ON pc.model = pr.model
   WHERE pr.maker = p.maker) AS avg_hd
FROM Product p
WHERE p.type = 'PC'
  AND p.maker IN (SELECT maker FROM Product WHERE type = 'Printer');

-- пункт 9
SELECT s.name, c.numGuns, c.bore, c.displacement, c.type, c.country, s.launched, s.class
FROM Ships s
JOIN Classes c ON s.class = c.class
WHERE (CASE WHEN c.numGuns = 8 THEN 1 ELSE 0 END +
       CASE WHEN c.bore = 15 THEN 1 ELSE 0 END +
       CASE WHEN c.displacement = 32000 THEN 1 ELSE 0 END +
       CASE WHEN c.type = 'bb' THEN 1 ELSE 0 END +
       CASE WHEN c.country = 'USA' THEN 1 ELSE 0 END +
       CASE WHEN s.launched = 1915 THEN 1 ELSE 0 END +
       CASE WHEN s.class = 'Kongo' THEN 1 ELSE 0 END) >= 4;

-- пункт 10
SELECT 'PC' AS type, model, MIN(price) AS min_price
FROM PC
GROUP BY model
UNION
SELECT 'Laptop' AS type, model, MIN(price) AS min_price
FROM Laptop
GROUP BY model
UNION
SELECT 'Printer' AS type, model, MIN(price) AS min_price
FROM Printer
GROUP BY model;
