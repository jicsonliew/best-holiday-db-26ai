-- BH26_VIDEO only. Run one statement at a time with F9 (Fn+F9 on Mac).
-- 1. Jicson | Refresh BOOKING > Columns to show REMARKS.
ALTER TABLE booking ADD (remarks VARCHAR2(200));

-- 2. Xiao Wei | Change departure 1004 from MYR 2,388 to MYR 2,588.
UPDATE departure SET package_price = 2588.00 WHERE departure_id = 1004;

-- 3. Daniel | Count and sum confirmed payments before refunds.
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

-- 4. Joyce | Compare each departure with the average price.
SELECT d.departure_id, p.package_name, d.departure_date, d.package_price
FROM departure d
INNER JOIN tour_package p ON p.package_id = d.package_id
WHERE d.package_price > (SELECT AVG(package_price) FROM departure)
ORDER BY d.package_price DESC;
