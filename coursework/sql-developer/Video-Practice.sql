-- Best Holiday Local | Use Run Statement on one SELECT at a time.
SELECT USER AS schema_name, SYS_CONTEXT('USERENV','CON_NAME') AS service_pdb,
       (SELECT COUNT(*) FROM user_tables) AS tables,
       (SELECT COUNT(*) FROM booking) AS bookings
FROM dual;

SELECT booking_id, customer_id, departure_id, booking_status
FROM booking
ORDER BY booking_id;

SELECT p.package_id, p.package_name,
       COUNT(pay.payment_id) AS confirmed_payments,
       COALESCE(SUM(pay.payment_amount), 0) AS gross_receipts
FROM tour_package p
LEFT OUTER JOIN departure d ON d.package_id = p.package_id
LEFT OUTER JOIN booking b ON b.departure_id = d.departure_id
LEFT OUTER JOIN payment pay ON pay.booking_id = b.booking_id
                            AND pay.payment_status = 'CONFIRMED'
GROUP BY p.package_id, p.package_name
ORDER BY gross_receipts DESC, p.package_id;

SELECT d.departure_id, p.package_name, d.departure_date, d.package_price
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE d.package_price > (SELECT AVG(package_price) FROM departure)
ORDER BY d.package_price DESC;
