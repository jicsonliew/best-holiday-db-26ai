# Query results for report sections 8.3 and 8.4

These results use the original 113-row dataset before the changes in script 04. Each result links to the SQL and the captured Oracle output.

## 8.3 Search and nested queries

### M2-S01 · Customer names starting with Lim

```sql
SELECT customer_id, customer_name, ic_number, phone_number
FROM customer
WHERE customer_name LIKE 'Lim%'
ORDER BY customer_name;
```

Customer IDs 1000, 1002, in name order [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-S01.png)


### M2-S02 · Case-insensitive Japan package search

```sql
SELECT package_id, package_name, destination, hotel_name
FROM tour_package
WHERE UPPER(package_name) LIKE UPPER('%japan%')
ORDER BY package_name;
```

Package 1002, Japan Sakura Highlights 8D [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-S02.png)


### M2-S03 · Departures in Jan–Mar 2027

```sql
SELECT d.departure_id, p.package_name, d.departure_date, d.package_price, d.departure_status
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE TRUNC(d.departure_date) BETWEEN DATE '2027-01-01' AND DATE '2027-03-31'
ORDER BY d.departure_date;
```

Departure IDs 1002, 1000, 1001 in travel-date order [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-S03.png)


### M2-S04 · Open China or South Korea departures at RM 4,500 or less

```sql
SELECT d.departure_id, p.package_name, p.destination, d.departure_date, d.package_price
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE d.departure_status = 'OPEN'
  AND d.package_price <= 4500
  AND (p.destination = 'China' OR p.destination = 'South Korea')
ORDER BY d.package_price;
```

1000 at RM 3,888, then 1002 at RM 4,288 [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-S04.png)


### M2-S05 · November 2026 pending bookings

```sql
SELECT b.booking_id, c.customer_name, c.phone_number, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
WHERE b.booking_status = 'PENDING'
  AND TRUNC(b.booking_date) BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
ORDER BY b.booking_date;
```

1002 (15 Nov), 1006 (28 Nov) [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-S05.png)


### M2-S06 · Pending or failed payments of at least RM 500

```sql
SELECT payment_id, booking_id, receipt_number, payment_date, payment_amount, payment_method, payment_status
FROM payment
WHERE (payment_status = 'PENDING' OR payment_status = 'FAILED')
  AND payment_amount >= 500
ORDER BY payment_date;
```

Payment 1003 at RM 500 and 1008 at RM 800, both pending [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-S06.png)


### M2-S07 · Passports expiring in 2027

```sql
SELECT customer_id, customer_name, phone_number, passport_number, passport_expiry_date
FROM customer
WHERE TRUNC(passport_expiry_date) BETWEEN DATE '2027-01-01' AND DATE '2027-12-31'
ORDER BY passport_expiry_date;
```

1003 (8 Jun), then 1007 (12 Aug) [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-S07.png)


### M2-N01 · Lead customers on confirmed departures

```sql
SELECT customer_id, customer_name, phone_number
FROM customer
WHERE customer_id IN (SELECT b.customer_id
                      FROM booking b
                      WHERE b.departure_id IN (SELECT d.departure_id
                                               FROM departure d
                                               WHERE d.departure_status = 'CONFIRMED'))
ORDER BY customer_id;
```

Customers 1000, 1001, 1005, 1006, 1007, 1009 from departures 1001 and 1003 [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-N01.png)


### M2-N02 · Customers absent from the passenger list

```sql
-- (booking_passenger.customer_id is NOT NULL, so NOT IN is safe here.)
SELECT customer_id, customer_name, phone_number
FROM customer
WHERE customer_id NOT IN (SELECT bp.customer_id FROM booking_passenger bp)
ORDER BY customer_id;
```

Customer 1008 only [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-N02.png)


### M2-N03 · Confirmed or completed bookings without an invoice

```sql
-- LIVE DEMO BACKUP (SQL 4). Answers: "Which bookings still need an invoice?"
SELECT b.booking_id, c.customer_name, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
WHERE b.booking_status IN ('CONFIRMED', 'COMPLETED')
  AND NOT EXISTS (SELECT 1 FROM invoice i WHERE i.booking_id = b.booking_id)
ORDER BY b.booking_id;
```

Booking 1007 only [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-N03.png)


### M2-N04 · Bookings with unverified insurance

```sql
SELECT b.booking_id, c.customer_name, d.departure_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
INNER JOIN departure d ON d.departure_id = b.departure_id
WHERE EXISTS (SELECT 1
              FROM insurance i
              WHERE i.booking_id = b.booking_id
                AND i.insurance_verified = 'N')
ORDER BY d.departure_date;
```

Booking 1005 only [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-N04.png)


### M2-N05 · Departure prices above the seed average of RM 3,971.33

```sql
-- LIVE DEMO (SQL 4). Inner query = average price of all departures. Outer query = departures above it.
SELECT d.departure_id, p.package_name, d.departure_date, d.package_price
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE d.package_price > (SELECT AVG(package_price) FROM departure)
ORDER BY d.package_price DESC;
```

1003 at RM 6,888, then 1002 at RM 4,288 [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-N05.png)


### M2-N06 · Passenger prices above their own room-type average

```sql
SELECT bp.booking_id, c.customer_name, r.room_type_name, bp.price_at_booking
FROM booking_passenger bp
INNER JOIN customer c ON c.customer_id = bp.customer_id
INNER JOIN room_type r ON r.room_type_id = bp.room_type_id
WHERE bp.price_at_booking > (SELECT AVG(bp2.price_at_booking)
                             FROM booking_passenger bp2
                             WHERE bp2.room_type_id = bp.room_type_id)
ORDER BY r.room_type_name, bp.booking_id;
```

Double 1005 at RM 6,888, Triple 1008 at RM 7,038, Twin 1004 at RM 6,888 [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-N06.png)


### M2-N07 · Staff who handled a cancelled booking

```sql
SELECT staff_id, staff_name, username
FROM staff
WHERE staff_id IN (SELECT b.staff_id FROM booking b WHERE b.booking_status = 'CANCELLED')
ORDER BY staff_id;
```

Staff 1000, handler of cancelled booking 1003 [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-N07.png)


### M2-V01 · Seat availability view creation

```sql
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
```

VW_DEPARTURE_SEATS creates successfully [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-V01.png)


### M2-V01T · Active seat counts and remaining seats, ordered by seats left

```sql
SELECT departure_id, package_name, departure_date, seats_booked, seats_left
FROM vw_departure_seats
WHERE seats_booked > 0
ORDER BY seats_left;
```

Departure IDs and booked/left counts: 1001 (6/18), 1005 (2/20), 1003 (3/21), 1000 (1/23) [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-V01T.png)


### M2-V02 · Unpaid bookings view creation

```sql
CREATE OR REPLACE VIEW vw_unpaid_bookings AS
SELECT b.booking_id, c.customer_name, c.phone_number, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
WHERE b.booking_status <> 'CANCELLED'
  AND NOT EXISTS (SELECT 1
                  FROM payment p
                  WHERE p.booking_id = b.booking_id
                    AND p.payment_status = 'CONFIRMED');
```

VW_UNPAID_BOOKINGS creates successfully [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-V02.png)


### M2-V02T · Non-cancelled bookings without confirmed payments

```sql
SELECT booking_id, customer_name, phone_number, booking_date, booking_status
FROM vw_unpaid_bookings
ORDER BY booking_date;
```

Bookings 1002, 1006, 1008, oldest first [Oracle result](../member-2-query-handoff/02_Screenshots/M2/M2-V02T.png)

## 8.4 Joins and aggregates

### M3-J01 · Every booking matched to its lead customer

```sql
SELECT b.booking_id, c.customer_name, b.booking_date, b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id = b.customer_id
ORDER BY b.booking_id;
```

11 rows, one per booking (1000 to 1010) [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-J01.png)


### M3-J02 · Each booking with its package, destination and travel date

```sql
SELECT b.booking_id, p.package_name, p.destination, d.departure_date
FROM booking b
INNER JOIN departure d ON d.departure_id = b.departure_id
INNER JOIN tour_package p ON p.package_id = d.package_id
ORDER BY d.departure_date, b.booking_id;
```

11 rows by departure date; 1009 and 1010 (Taiwan, 20 Dec 2026) first, 1004, 1005 and 1008 (Japan, 1 Apr 2027) last [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-J02.png)


### M3-J03 · Traveller list with room type and agreed price

```sql
SELECT bp.booking_id, c.customer_id, c.customer_name, r.room_type_name,
       bp.price_at_booking
FROM booking_passenger bp
INNER JOIN customer c ON c.customer_id = bp.customer_id
INNER JOIN room_type r ON r.room_type_id = bp.room_type_id
ORDER BY bp.booking_id, c.customer_id;
```

13 rows, one per traveller; booking 1001 has 3 travellers [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-J03.png)


### M3-J04 · LEFT OUTER JOIN finds customers with no booking

```sql
SELECT c.customer_id, c.customer_name
FROM customer c
LEFT OUTER JOIN booking b ON b.customer_id = c.customer_id
WHERE b.booking_id IS NULL
ORDER BY c.customer_id;
```

1 row: customer 1008, Wong Kar Kee [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-J04.png)


### M3-J05 · Staff member who handled each booking

```sql
SELECT b.booking_id, s.staff_name, b.booking_status
FROM booking b
INNER JOIN staff s ON s.staff_id = b.staff_id
ORDER BY b.booking_id;
```

11 rows; 1003 Lau Jing Ying, 1004 and 1005 Joyce Wong, 1006 and 1007 Tan Mei Ling [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-J05.png)


### M3-J06 · Payments with their booking and status

```sql
SELECT b.booking_id, p.payment_id, p.receipt_number, p.payment_type,
       p.payment_amount, p.payment_status
FROM booking b
INNER JOIN payment p ON p.booking_id = b.booking_id
ORDER BY b.booking_id, p.payment_id;
```

13 rows; booking 1003 payment VOID, 1002 and 1008 PENDING; booking 1006 not listed (no payment) [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-J06.png)


### M3-A01 · Booking count per customer, including zero

```sql
SELECT c.customer_id, c.customer_name, COUNT(b.booking_id) AS total_bookings
FROM customer c
LEFT OUTER JOIN booking b ON b.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_bookings DESC, c.customer_id;
```

10 rows; 1000 and 1001 have 2, Wong Kar Kee has 0 (last) [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-A01.png)


### M3-A02 · Confirmed receipts per package

```sql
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
```

China 4 payments RM 5,688; Taiwan 4, RM 5,376; Japan 2, RM 4,000; Korea 0; Vietnam 0 [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-A02.png)


### M3-A03 · Average departure price per package

```sql
SELECT p.package_id, p.package_name, COUNT(d.departure_id) AS departure_count,
       ROUND(AVG(d.package_price), 2) AS avg_departure_price
FROM tour_package p
INNER JOIN departure d ON d.package_id = p.package_id
GROUP BY p.package_id, p.package_name
ORDER BY avg_departure_price DESC, p.package_id;
```

Japan 6888; Korea 4288; China 3788 (2 departures); Taiwan 2688; Vietnam 2388 [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-A03.png)


### M3-A04 · Lowest and highest booked price per room type

```sql
SELECT r.room_type_id, r.room_type_name,
       MIN(bp.price_at_booking) AS lowest_booked_price,
       MAX(bp.price_at_booking) AS highest_booked_price
FROM room_type r
INNER JOIN booking_passenger bp ON bp.room_type_id = r.room_type_id
GROUP BY r.room_type_id, r.room_type_name
ORDER BY r.room_type_id;
```

Twin 2688 to 6888; Double 2688 to 6888; Triple 4038 to 7038; Single 4888 to 4888 [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-A04.png)


### M3-A05 · HAVING: customers with at least 2 confirmed or completed bookings

```sql
SELECT c.customer_id, c.customer_name, COUNT(b.booking_id) AS successful_bookings
FROM customer c
INNER JOIN booking b ON b.customer_id = c.customer_id
WHERE b.booking_status IN ('CONFIRMED', 'COMPLETED')
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(b.booking_id) >= 2
ORDER BY successful_bookings DESC, c.customer_id;
```

1 row: Lim Ah Chong (1000) with 2 [Oracle result](../member-3-query-handoff/02_Screenshots/M3/M3-A05.png)
