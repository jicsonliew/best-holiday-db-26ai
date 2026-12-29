-- Best Holiday Local | Select one statement and run it with Fn + F9.
-- 1. Active passenger counts and remaining capacity.
SELECT d.departure_id, p.package_name, d.departure_status, v.seats_booked,
       v.seats_left, s.staff_name AS tour_leader
FROM vw_departure_seats v
JOIN departure d ON d.departure_id=v.departure_id
JOIN tour_package p ON p.package_id=d.package_id
LEFT JOIN staff s ON s.staff_id=d.tour_leader_id
ORDER BY v.seats_booked DESC, d.departure_id;

-- 2. Amount paid and outstanding on approved instalment plans.
SELECT b.booking_id, c.customer_name, i.invoice_total, ip.agreed_plan_amount,
       SUM(CASE WHEN p.payment_status='CONFIRMED' THEN p.payment_amount ELSE 0 END) AS paid,
       i.invoice_total - SUM(CASE WHEN p.payment_status='CONFIRMED' THEN p.payment_amount ELSE 0 END) AS balance_due
FROM booking b JOIN customer c ON c.customer_id=b.customer_id
JOIN invoice i ON i.booking_id=b.booking_id
JOIN instalment_plan ip ON ip.booking_id=b.booking_id
JOIN payment p ON p.booking_id=b.booking_id
GROUP BY b.booking_id,c.customer_name,i.invoice_total,ip.agreed_plan_amount
ORDER BY b.booking_id;

-- 3. Verify the four new cancellations against the applicable policy tiers.
SELECT c.booking_id, d.departure_date-c.cancellation_date AS days_before,
       cp.charge_percentage, c.cancellation_charge, c.refundable_amount,
       r.refund_amount AS actually_refunded, r.refund_letter_no
FROM cancellation c JOIN booking b ON b.booking_id=c.booking_id
JOIN departure d ON d.departure_id=b.departure_id
JOIN cancellation_policy cp ON cp.policy_id=c.policy_id
JOIN refund r ON r.cancellation_id=c.cancellation_id
WHERE r.refund_letter_no LIKE 'BH26-DEMO-L-%'
ORDER BY cp.charge_percentage;

-- 4. Records that have no confirmed payment.
SELECT booking_id, customer_name, booking_status FROM vw_unpaid_bookings ORDER BY booking_id;
