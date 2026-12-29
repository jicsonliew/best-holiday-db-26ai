-- Best Holiday Local | Select one statement and use Run Statement (F9).

-- Table list and column counts

SELECT table_name, COUNT(*) AS columns_per_table
FROM user_tab_columns
WHERE table_name IN ('TOUR_PACKAGE', 'DEPARTMENT', 'STAFF_ROLE', 'STAFF', 'DEPARTURE', 'FLIGHT', 'CUSTOMER', 'AGENT', 'ROOM_TYPE', 'BOOKING', 'BOOKING_PASSENGER', 'INSURANCE', 'INSURANCE_FAMILY_MEMBER', 'PAYMENT', 'INSTALMENT_PLAN', 'INVOICE', 'CANCELLATION_POLICY', 'CANCELLATION', 'REFUND', 'AUDIT_LOG')
GROUP BY table_name ORDER BY table_name;

-- Table 01 | TOUR_PACKAGE

SELECT * FROM tour_package;

-- Table 02 | DEPARTMENT

SELECT * FROM department;

-- Table 03 | STAFF_ROLE

SELECT * FROM staff_role;

-- Table 04 | STAFF

SELECT * FROM staff;

-- Table 05 | DEPARTURE

SELECT * FROM departure;

-- Table 06 | FLIGHT

SELECT * FROM flight;

-- Table 07 | CUSTOMER

SELECT * FROM customer;

-- Table 08 | AGENT

SELECT * FROM agent;

-- Table 09 | ROOM_TYPE

SELECT * FROM room_type;

-- Table 10 | BOOKING

SELECT * FROM booking;

-- Table 11 | BOOKING_PASSENGER

SELECT * FROM booking_passenger;

-- Table 12 | INSURANCE

SELECT * FROM insurance;

-- Table 13 | INSURANCE_FAMILY_MEMBER

SELECT * FROM insurance_family_member;

-- Table 14 | PAYMENT

SELECT * FROM payment;

-- Table 15 | INSTALMENT_PLAN

SELECT * FROM instalment_plan;

-- Table 16 | INVOICE

SELECT * FROM invoice;

-- Table 17 | CANCELLATION_POLICY

SELECT * FROM cancellation_policy;

-- Table 18 | CANCELLATION

SELECT * FROM cancellation;

-- Table 19 | REFUND

SELECT * FROM refund;

-- Table 20 | AUDIT_LOG

SELECT * FROM audit_log;

-- M3-J01 | Booking tracking | Match each booking to its lead customer and show its status.
SELECT b.booking_id, c.customer_name, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
ORDER BY b.booking_id;

-- M3-J02 | Departure tracking | Identify the tour package and travel date for each booking.
SELECT b.booking_id, p.package_name, p.destination, d.departure_date
FROM booking b
INNER JOIN departure d ON d.departure_id = b.departure_id
INNER JOIN tour_package p ON p.package_id = d.package_id
ORDER BY d.departure_date, b.booking_id;

-- M3-J03 | Passenger and room tracking | Produce a traveller list with the room and agreed price.
SELECT bp.booking_id, c.customer_id, c.customer_name, r.room_type_name,
       bp.price_at_booking
FROM booking_passenger bp
INNER JOIN customer c ON c.customer_id = bp.customer_id
INNER JOIN room_type r ON r.room_type_id = bp.room_type_id
ORDER BY bp.booking_id, c.customer_id;

-- M3-J04 | Customer follow-up | Find customers who have never been the lead customer on a booking.
SELECT c.customer_id, c.customer_name
FROM customer c
LEFT OUTER JOIN booking b ON b.customer_id = c.customer_id
WHERE b.booking_id IS NULL
ORDER BY c.customer_id;

-- M3-J05 | Staff accountability | Show which staff member handled each booking.
SELECT b.booking_id, s.staff_name, b.booking_status
FROM booking b
INNER JOIN staff s ON s.staff_id = b.staff_id
ORDER BY b.booking_id;

-- M3-J06 | Payment tracking | List each recorded payment with its booking and status.
SELECT b.booking_id, p.payment_id, p.receipt_number, p.payment_type,
       p.payment_amount, p.payment_status
FROM booking b
INNER JOIN payment p ON p.booking_id = b.booking_id
ORDER BY b.booking_id, p.payment_id;

-- M3-A01 | Customer activity report | Count bookings per lead customer, including zero.
SELECT c.customer_id, c.customer_name, COUNT(b.booking_id) AS total_bookings
FROM customer c
LEFT OUTER JOIN booking b ON b.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_bookings DESC, c.customer_id;

-- M3-A02 | Package sales receipts report | Sum confirmed payments by package for management.
-- LIVE DEMO (SQL 3). Gross receipts include confirmed deposits and instalments before refunds.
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

-- M3-A03 | Package pricing report | Calculate the average listed departure price by package.
SELECT p.package_id, p.package_name, COUNT(d.departure_id) AS departure_count,
       ROUND(AVG(d.package_price), 2) AS avg_departure_price
FROM tour_package p
INNER JOIN departure d ON d.package_id = p.package_id
GROUP BY p.package_id, p.package_name
ORDER BY avg_departure_price DESC, p.package_id;

-- M3-A04 | Room pricing report | Show the range of actual per-passenger prices by room type.
SELECT r.room_type_id, r.room_type_name,
       MIN(bp.price_at_booking) AS lowest_booked_price,
       MAX(bp.price_at_booking) AS highest_booked_price
FROM room_type r
INNER JOIN booking_passenger bp ON bp.room_type_id = r.room_type_id
GROUP BY r.room_type_id, r.room_type_name
ORDER BY r.room_type_id;

-- M3-A05 | Repeat customer report | Find lead customers with at least two confirmed or completed bookings.
SELECT c.customer_id, c.customer_name, COUNT(b.booking_id) AS successful_bookings
FROM customer c
INNER JOIN booking b ON b.customer_id = c.customer_id
WHERE b.booking_status IN ('CONFIRMED', 'COMPLETED')
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(b.booking_id) >= 2
ORDER BY successful_bookings DESC, c.customer_id;

-- M2-S01 | Customer registration | Find customers whose name starts with "Lim" (staff then check the IC number to tell similar names apart).
SELECT customer_id, customer_name, ic_number, phone_number
FROM customer
WHERE customer_name LIKE 'Lim%'
ORDER BY customer_name;

-- M2-S02 | Tour enquiries | Find a package by keyword anywhere in its name, ignoring upper or lower case.
SELECT package_id, package_name, destination, hotel_name
FROM tour_package
WHERE UPPER(package_name) LIKE UPPER('%japan%')
ORDER BY package_name;

-- M2-S03 | Departure planning | List departures leaving between 1 January and 31 March 2027 (whole last day included), earliest first.
SELECT d.departure_id, p.package_name, d.departure_date, d.package_price, d.departure_status
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE TRUNC(d.departure_date) BETWEEN DATE '2027-01-01' AND DATE '2027-03-31'
ORDER BY d.departure_date;

-- M2-S04 | Tour enquiries | Find OPEN departures priced at RM 4,500 or less that go to China or South Korea, cheapest first.
SELECT d.departure_id, p.package_name, p.destination, d.departure_date, d.package_price
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE d.departure_status = 'OPEN'
  AND d.package_price <= 4500
  AND (p.destination = 'China' OR p.destination = 'South Korea')
ORDER BY d.package_price;

-- M2-S05 | Booking follow-up | Find PENDING bookings made in November 2026 (whole last day included) so staff can chase the customer.
SELECT b.booking_id, c.customer_name, c.phone_number, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
WHERE b.booking_status = 'PENDING'
  AND TRUNC(b.booking_date) BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
ORDER BY b.booking_date;

-- M2-S06 | Payment tracking | Find payments of RM 500 or more that are still PENDING or FAILED, oldest first.
SELECT payment_id, booking_id, receipt_number, payment_date, payment_amount, payment_method, payment_status
FROM payment
WHERE (payment_status = 'PENDING' OR payment_status = 'FAILED')
  AND payment_amount >= 500
ORDER BY payment_date;

-- M2-S07 | Customer registration | Find customers whose passport expires during 2027 (whole last day included) so staff can remind them before they travel.
SELECT customer_id, customer_name, phone_number, passport_number, passport_expiry_date
FROM customer
WHERE TRUNC(passport_expiry_date) BETWEEN DATE '2027-01-01' AND DATE '2027-12-31'
ORDER BY passport_expiry_date;

-- M2-N01 | Customer follow-up | IN (two levels): list lead customers who booked a departure that is already CONFIRMED.
SELECT customer_id, customer_name, phone_number
FROM customer
WHERE customer_id IN (SELECT b.customer_id
                      FROM booking b
                      WHERE b.departure_id IN (SELECT d.departure_id
                                               FROM departure d
                                               WHERE d.departure_status = 'CONFIRMED'))
ORDER BY customer_id;

-- M2-N02 | Customer follow-up | NOT IN: find registered customers who are not a passenger on any booking.
-- (booking_passenger.customer_id is NOT NULL, so NOT IN is safe here.)
SELECT customer_id, customer_name, phone_number
FROM customer
WHERE customer_id NOT IN (SELECT bp.customer_id FROM booking_passenger bp)
ORDER BY customer_id;

-- M2-N03 | Invoice tracking | NOT EXISTS: find CONFIRMED or COMPLETED bookings that do not have an invoice yet.
-- LIVE DEMO BACKUP (SQL 4). Answers: "Which bookings still need an invoice?"
SELECT b.booking_id, c.customer_name, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
WHERE b.booking_status IN ('CONFIRMED', 'COMPLETED')
  AND NOT EXISTS (SELECT 1 FROM invoice i WHERE i.booking_id = b.booking_id)
ORDER BY b.booking_id;

-- M2-N04 | Insurance verification | EXISTS: find bookings that have at least one traveller whose insurance is not yet verified.
SELECT b.booking_id, c.customer_name, d.departure_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
INNER JOIN departure d ON d.departure_id = b.departure_id
WHERE EXISTS (SELECT 1
              FROM insurance i
              WHERE i.booking_id = b.booking_id
                AND i.insurance_verified = 'N')
ORDER BY d.departure_date;

-- M2-N05 | Package pricing | Scalar subquery: find departures priced above the average departure price.
-- LIVE DEMO (SQL 4). Inner query = average price of all departures. Outer query = departures above it.
SELECT d.departure_id, p.package_name, d.departure_date, d.package_price
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE d.package_price > (SELECT AVG(package_price) FROM departure)
ORDER BY d.package_price DESC;

-- M2-N06 | Room pricing | Correlated subquery: find passengers whose agreed price is above the average price for their own room type.
SELECT bp.booking_id, c.customer_name, r.room_type_name, bp.price_at_booking
FROM booking_passenger bp
INNER JOIN customer c ON c.customer_id = bp.customer_id
INNER JOIN room_type r ON r.room_type_id = bp.room_type_id
WHERE bp.price_at_booking > (SELECT AVG(bp2.price_at_booking)
                             FROM booking_passenger bp2
                             WHERE bp2.room_type_id = bp.room_type_id)
ORDER BY r.room_type_name, bp.booking_id;

-- M2-N07 | Staff accountability | IN: find the staff who handled a CANCELLED booking.
SELECT staff_id, staff_name, username
FROM staff
WHERE staff_id IN (SELECT b.staff_id FROM booking b WHERE b.booking_status = 'CANCELLED')
ORDER BY staff_id;

-- M2-V01T | Departure planning | Use the view: departures that already have bookings, fewest seats left first.
SELECT departure_id, package_name, departure_date, seats_booked, seats_left
FROM vw_departure_seats
WHERE seats_booked > 0
ORDER BY seats_left;

-- M2-V02T | Payment tracking | Use the view: list the unpaid bookings, oldest first.
SELECT booking_id, customer_name, phone_number, booking_date, booking_status
FROM vw_unpaid_bookings
ORDER BY booking_date;
