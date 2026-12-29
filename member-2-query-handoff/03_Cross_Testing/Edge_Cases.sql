-- Best Holiday | WIA2001 Assignment 2 | Member 2 cross-testing of Member 3 (05_queries_join_aggregate.sql)
-- Edge cases. Run in SQL*Plus after 01_ddl_create.sql and 03_dml_insert.sql.

-- T-A05-E | M3-A05 with the HAVING limit raised to 5, so no customer qualifies (expect no rows, no error)
SELECT c.customer_id, c.customer_name, COUNT(b.booking_id) AS successful_bookings
FROM customer c
INNER JOIN booking b ON b.customer_id = c.customer_id
WHERE b.booking_status IN ('CONFIRMED', 'COMPLETED')
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(b.booking_id) >= 5
ORDER BY successful_bookings DESC, c.customer_id;

-- T-A02-NULL | NULL receipt in a package sales report
WITH packages AS (
    SELECT 9001 package_id FROM dual UNION ALL SELECT 9002 FROM dual
), receipts AS (
    SELECT 9001 package_id, 1 payment_id, 500 amount FROM dual
    UNION ALL SELECT 9001, 2, CAST(NULL AS NUMBER) FROM dual
)
SELECT p.package_id, COUNT(r.payment_id), COUNT(r.amount), COALESCE(SUM(r.amount),0)
FROM packages p LEFT OUTER JOIN receipts r ON r.package_id=p.package_id
GROUP BY p.package_id ORDER BY p.package_id;
