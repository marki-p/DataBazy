USE concert_ua_db;

-- пункт 1
SELECT DISTINCT t.ticket_id, e.title, t.price, t.status, t.barcode
FROM tickets t
JOIN events e ON t.event_id = e.event_id
LEFT JOIN event_artists ea ON e.event_id = ea.event_id
WHERE ea.artist_id = 10
   OR (e.event_type = 'Концерт'
       AND e.start_datetime > '2026-11-20 00:00:00'
       AND (SELECT COUNT(*) FROM tickets t2 WHERE t2.event_id = e.event_id AND t2.status = 'AVAILABLE') > 5);

-- пункт 2
SELECT e.event_type,
       COUNT(oi.order_item_id) AS sold_tickets_count,
       AVG(oi.unit_price) AS avg_ticket_price
FROM events e
JOIN tickets t ON e.event_id = t.event_id
JOIN order_items oi ON t.ticket_id = oi.ticket_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_date BETWEEN '2026-09-23 00:00:00' AND '2026-09-30 23:59:59'
GROUP BY e.event_type;

-- пункт 3
SELECT e.event_id, e.title, COUNT(t.ticket_id) AS sold_tickets_count
FROM events e
JOIN tickets t ON e.event_id = t.event_id
WHERE t.status = 'SOLD'
GROUP BY e.event_id, e.title
HAVING COUNT(t.ticket_id) > 10;

-- пункт 4
SELECT o.order_id,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       e.title AS event_title,
       a.name AS artist_name,
       COUNT(oi.ticket_id) AS tickets_count,
       dm.name AS delivery_method
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN delivery_methods dm ON o.delivery_method_id = dm.delivery_method_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN tickets t ON oi.ticket_id = t.ticket_id
JOIN events e ON t.event_id = e.event_id
JOIN event_artists ea ON e.event_id = ea.event_id AND ea.is_headliner = 1
JOIN artists a ON ea.artist_id = a.artist_id
GROUP BY o.order_id, c.first_name, c.last_name, e.title, a.name, dm.name;

-- пункт 5
SELECT DISTINCT c.customer_id, c.first_name, c.last_name, c.email, c.phone
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN tickets t ON oi.ticket_id = t.ticket_id
WHERE t.event_id = (
    SELECT t2.event_id
    FROM orders o2
    JOIN order_items oi2 ON o2.order_id = oi2.order_id
    JOIN tickets t2 ON oi2.ticket_id = t2.ticket_id
    WHERE o2.order_date >= DATE_SUB('2026-10-01', INTERVAL 1 MONTH)
    GROUP BY t2.event_id
    ORDER BY COUNT(DISTINCT o2.order_id) DESC
    LIMIT 1
);
