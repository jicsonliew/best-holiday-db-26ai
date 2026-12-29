SELECT b.booking_id, c.customer_name, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
ORDER BY b.booking_id;

SELECT b.booking_id, p.package_name, p.destination, d.departure_date
FROM booking b
INNER JOIN departure d ON d.departure_id = b.departure_id
INNER JOIN tour_package p ON p.package_id = d.package_id
ORDER BY d.departure_date, b.booking_id;

SELECT bp.booking_id, c.customer_id, c.customer_name, r.room_type_name,
       bp.price_at_booking
FROM booking_passenger bp
INNER JOIN customer c ON c.customer_id = bp.customer_id
INNER JOIN room_type r ON r.room_type_id = bp.room_type_id
ORDER BY bp.booking_id, c.customer_id;

SELECT c.customer_id, c.customer_name
FROM customer c
LEFT OUTER JOIN booking b ON b.customer_id = c.customer_id
WHERE b.booking_id IS NULL
ORDER BY c.customer_id;

SELECT b.booking_id, s.staff_name, b.booking_status
FROM booking b
INNER JOIN staff s ON s.staff_id = b.staff_id
ORDER BY b.booking_id;

SELECT b.booking_id, p.payment_id, p.receipt_number, p.payment_type,
       p.payment_amount, p.payment_status
FROM booking b
INNER JOIN payment p ON p.booking_id = b.booking_id
ORDER BY b.booking_id, p.payment_id;

SELECT c.customer_id, c.customer_name, COUNT(b.booking_id) AS total_bookings
FROM customer c
LEFT OUTER JOIN booking b ON b.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_bookings DESC, c.customer_id;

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

SELECT p.package_id, p.package_name, COUNT(d.departure_id) AS departure_count,
       ROUND(AVG(d.package_price), 2) AS avg_departure_price
FROM tour_package p
INNER JOIN departure d ON d.package_id = p.package_id
GROUP BY p.package_id, p.package_name
ORDER BY avg_departure_price DESC, p.package_id;

SELECT r.room_type_id, r.room_type_name,
       MIN(bp.price_at_booking) AS lowest_booked_price,
       MAX(bp.price_at_booking) AS highest_booked_price
FROM room_type r
INNER JOIN booking_passenger bp ON bp.room_type_id = r.room_type_id
GROUP BY r.room_type_id, r.room_type_name
ORDER BY r.room_type_id;

SELECT c.customer_id, c.customer_name, COUNT(b.booking_id) AS successful_bookings
FROM customer c
INNER JOIN booking b ON b.customer_id = c.customer_id
WHERE b.booking_status IN ('CONFIRMED', 'COMPLETED')
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(b.booking_id) >= 2
ORDER BY successful_bookings DESC, c.customer_id;
