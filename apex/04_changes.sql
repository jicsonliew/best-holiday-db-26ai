SELECT customer_name, phone_number FROM customer WHERE customer_id = 1006;
UPDATE customer SET phone_number = '012-1234567' WHERE customer_id = 1006;
SELECT customer_name, phone_number FROM customer WHERE customer_id = 1006;

SELECT departure_id, package_price FROM departure WHERE departure_id = 1004;
UPDATE departure SET package_price = 2588.00 WHERE departure_id = 1004;
SELECT departure_id, package_price FROM departure WHERE departure_id = 1004;

SELECT room_type_name, extra_charge FROM room_type WHERE extra_charge > 0;
UPDATE room_type SET extra_charge = extra_charge + 50 WHERE extra_charge > 0;
SELECT room_type_name, extra_charge FROM room_type WHERE extra_charge > 0;

SELECT booking_id, booking_date, booking_status FROM booking
 WHERE booking_status = 'PENDING' AND booking_date < DATE '2026-12-01';
UPDATE booking SET booking_status = 'CONFIRMED'
 WHERE booking_status = 'PENDING' AND booking_date < DATE '2026-12-01';
SELECT booking_id, booking_date, booking_status FROM booking
 WHERE booking_date < DATE '2026-12-01';

SELECT insurance_id, policy_no, insurance_verified FROM insurance WHERE insurance_id = 1003;
UPDATE insurance SET insurance_verified = 'Y' WHERE insurance_id = 1003;
SELECT insurance_id, policy_no, insurance_verified FROM insurance WHERE insurance_id = 1003;

INSERT INTO audit_log (staff_id, table_name, record_id, column_name, action_type, old_value, new_value)
 VALUES (1000, 'DEPARTURE', '1004', 'PACKAGE_PRICE', 'UPDATE', '2388', '2588');
SELECT audit_id, staff_id, table_name, record_id, column_name, action_type, old_value, new_value
  FROM audit_log WHERE record_id = '1004';


SELECT COUNT(*) AS audit_departure_rows FROM audit_log WHERE table_name = 'DEPARTURE';
DELETE FROM audit_log WHERE table_name = 'DEPARTURE';
SELECT COUNT(*) AS audit_departure_rows FROM audit_log WHERE table_name = 'DEPARTURE';

SELECT customer_id, customer_name FROM customer WHERE customer_id = 1001;
COMMIT;
BEGIN
    -- D-02 | Referential integrity | Attempt to remove a customer with dependent rows.
    DELETE FROM customer WHERE customer_id = 1001;
    RAISE_APPLICATION_ERROR(-20002, 'D-02 unexpectedly succeeded');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE <> -2292 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('D-02: ' || SQLERRM);
END;
/

BEGIN
    -- D-03.1 | Dependency-safe deletion | Remove matching insurance_family_member records before rollback.
    DELETE FROM insurance_family_member
     WHERE insurance_id IN (SELECT insurance_id FROM insurance WHERE booking_id IN (1001, 1008));
    -- D-03.2 | Dependency-safe deletion | Remove matching insurance records before rollback.
    DELETE FROM insurance WHERE booking_id IN (1001, 1008);
    -- D-03.3 | Dependency-safe deletion | Remove matching booking_passenger records before rollback.
    DELETE FROM booking_passenger WHERE booking_id IN (1001, 1008);
    -- D-03.4 | Dependency-safe deletion | Remove matching payment records before rollback.
    DELETE FROM payment WHERE booking_id IN (1001, 1008);
    -- D-03.5 | Dependency-safe deletion | Remove matching instalment_plan records before rollback.
    DELETE FROM instalment_plan WHERE booking_id IN (1001, 1008);
    -- D-03.6 | Dependency-safe deletion | Remove matching invoice records before rollback.
    DELETE FROM invoice WHERE booking_id IN (1001, 1008);
    -- D-03.7 | Dependency-safe deletion | Remove matching booking records before rollback.
    DELETE FROM booking WHERE customer_id = 1001;
    -- D-03.8 | Dependency-safe deletion | Remove matching customer records before rollback.
    DELETE FROM customer WHERE customer_id = 1001;
    -- D-04 | Recovery | Restore the 15 deleted rows.
    ROLLBACK;
END;
/

SELECT customer_id, customer_name FROM customer WHERE customer_id = 1001;
SELECT booking_id, customer_id, booking_status FROM booking WHERE booking_id IN (1001, 1008);
SELECT COUNT(*) AS payments_restored FROM payment WHERE booking_id IN (1001, 1008);


SELECT * FROM department;
SELECT * FROM staff_role;
SELECT * FROM staff;
SELECT * FROM tour_package;
SELECT * FROM departure;
SELECT * FROM flight;
SELECT * FROM customer;
SELECT * FROM agent;
SELECT * FROM room_type;
SELECT * FROM booking;
SELECT * FROM booking_passenger;
SELECT * FROM payment;
SELECT * FROM instalment_plan;
SELECT * FROM invoice;
SELECT * FROM cancellation_policy;
SELECT * FROM cancellation;
SELECT * FROM refund;
SELECT * FROM insurance;
SELECT * FROM insurance_family_member;
SELECT * FROM audit_log;
