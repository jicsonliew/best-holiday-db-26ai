SELECT customer_id, customer_name, ic_number, phone_number
FROM customer
WHERE customer_name LIKE 'Lim%'
ORDER BY customer_name;

SELECT package_id, package_name, destination, hotel_name
FROM tour_package
WHERE UPPER(package_name) LIKE UPPER('%japan%')
ORDER BY package_name;

SELECT d.departure_id, p.package_name, d.departure_date, d.package_price, d.departure_status
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE TRUNC(d.departure_date) BETWEEN DATE '2027-01-01' AND DATE '2027-03-31'
ORDER BY d.departure_date;

SELECT d.departure_id, p.package_name, p.destination, d.departure_date, d.package_price
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE d.departure_status = 'OPEN'
  AND d.package_price <= 4500
  AND (p.destination = 'China' OR p.destination = 'South Korea')
ORDER BY d.package_price;

SELECT b.booking_id, c.customer_name, c.phone_number, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
WHERE b.booking_status = 'PENDING'
  AND TRUNC(b.booking_date) BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
ORDER BY b.booking_date;

SELECT payment_id, booking_id, receipt_number, payment_date, payment_amount, payment_method, payment_status
FROM payment
WHERE (payment_status = 'PENDING' OR payment_status = 'FAILED')
  AND payment_amount >= 500
ORDER BY payment_date;

SELECT customer_id, customer_name, phone_number, passport_number, passport_expiry_date
FROM customer
WHERE TRUNC(passport_expiry_date) BETWEEN DATE '2027-01-01' AND DATE '2027-12-31'
ORDER BY passport_expiry_date;


SELECT customer_id, customer_name, phone_number
FROM customer
WHERE customer_id IN (SELECT b.customer_id
                      FROM booking b
                      WHERE b.departure_id IN (SELECT d.departure_id
                                               FROM departure d
                                               WHERE d.departure_status = 'CONFIRMED'))
ORDER BY customer_id;

SELECT customer_id, customer_name, phone_number
FROM customer
WHERE customer_id NOT IN (SELECT bp.customer_id FROM booking_passenger bp)
ORDER BY customer_id;

SELECT b.booking_id, c.customer_name, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
WHERE b.booking_status IN ('CONFIRMED', 'COMPLETED')
  AND NOT EXISTS (SELECT 1 FROM invoice i WHERE i.booking_id = b.booking_id)
ORDER BY b.booking_id;

SELECT b.booking_id, c.customer_name, d.departure_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
INNER JOIN departure d ON d.departure_id = b.departure_id
WHERE EXISTS (SELECT 1
              FROM insurance i
              WHERE i.booking_id = b.booking_id
                AND i.insurance_verified = 'N')
ORDER BY d.departure_date;

SELECT d.departure_id, p.package_name, d.departure_date, d.package_price
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE d.package_price > (SELECT AVG(package_price) FROM departure)
ORDER BY d.package_price DESC;

SELECT bp.booking_id, c.customer_name, r.room_type_name, bp.price_at_booking
FROM booking_passenger bp
INNER JOIN customer c ON c.customer_id = bp.customer_id
INNER JOIN room_type r ON r.room_type_id = bp.room_type_id
WHERE bp.price_at_booking > (SELECT AVG(bp2.price_at_booking)
                             FROM booking_passenger bp2
                             WHERE bp2.room_type_id = bp.room_type_id)
ORDER BY r.room_type_name, bp.booking_id;

SELECT staff_id, staff_name, username
FROM staff
WHERE staff_id IN (SELECT b.staff_id FROM booking b WHERE b.booking_status = 'CANCELLED')
ORDER BY staff_id;


CREATE OR REPLACE VIEW vw_departure_seats AS
SELECT d.departure_id, p.package_name, d.departure_date, d.departure_status,
       d.maximum_capacity,
       COUNT(bp.customer_id) AS seats_booked,
       d.maximum_capacity - COUNT(bp.customer_id) AS seats_left
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
LEFT OUTER JOIN booking b ON b.departure_id = d.departure_id
                         AND b.booking_status <> 'CANCELLED'
LEFT OUTER JOIN booking_passenger bp ON bp.booking_id = b.booking_id
GROUP BY d.departure_id, p.package_name, d.departure_date, d.departure_status, d.maximum_capacity;

SELECT departure_id, package_name, departure_date, seats_booked, seats_left
FROM vw_departure_seats
WHERE seats_booked > 0
ORDER BY seats_left;

CREATE OR REPLACE VIEW vw_unpaid_bookings AS
SELECT b.booking_id, c.customer_name, c.phone_number, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
WHERE b.booking_status <> 'CANCELLED'
  AND NOT EXISTS (SELECT 1
                  FROM payment p
                  WHERE p.booking_id = b.booking_id
                    AND p.payment_status = 'CONFIRMED');

SELECT booking_id, customer_name, phone_number, booking_date, booking_status
FROM vw_unpaid_bookings
ORDER BY booking_date;
