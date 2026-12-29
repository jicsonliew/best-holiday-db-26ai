WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Best Holiday Sdn Bhd | WIA2001 Assignment 2 | Member 1 | Phong Xiao Wei
-- 04_dml_update_delete.sql : UPDATE and DELETE (DML)
--
-- Run once in SQL*Plus against a fresh coursework seed. D-02 prints
-- the expected foreign-key rejection and stops on any other outcome.
-- D-03 and D-04 run as one block and undo only the child-first deletion.
-- The final SELECTs show the resulting table contents.
SET SERVEROUTPUT ON
-- Prerequisite: 01_ddl_create.sql (tables) and 03_dml_insert.sql (data)
-- must have been run first.
-- =====================================================================

-- ============ PART 1: UPDATE (U-01 to U-06) ==========================

-- U-01 | Maintain customer data | Update Ng Hui Yin's phone number
-- (1 row affected; customer 1006, phone 012-7788990 -> 012-1234567)
-- M1-V01 | DML verification | Inspect the affected rows at this step.
SELECT customer_name, phone_number FROM customer WHERE customer_id = 1006;
-- U-01 | Maintain customer data | Update Ng Hui Yin's phone number
UPDATE customer SET phone_number = '012-1234567' WHERE customer_id = 1006;
-- M1-V02 | DML verification | Inspect the affected rows at this step.
SELECT customer_name, phone_number FROM customer WHERE customer_id = 1006;

-- U-02 | Maintain departures | Manager-approved price change on departure
-- 1004 (1 row affected; package price 2388.00 -> 2588.00)
-- M1-V03 | DML verification | Inspect the affected rows at this step.
SELECT departure_id, package_price FROM departure WHERE departure_id = 1004;
-- U-02 | Maintain departures | Manager-approved price change on departure
UPDATE departure SET package_price = 2588.00 WHERE departure_id = 1004;
-- M1-V04 | DML verification | Inspect the affected rows at this step.
SELECT departure_id, package_price FROM departure WHERE departure_id = 1004;

-- U-03 | Maintain room types | ONE statement changes SEVERAL rows at once:
-- every room type with a surcharge gets a RM50 increase
-- (2 rows affected: Triple 150 -> 200, Single 600 -> 650)
-- M1-V05 | DML verification | Inspect the affected rows at this step.
SELECT room_type_name, extra_charge FROM room_type WHERE extra_charge > 0;
-- U-03 | Maintain room types | ONE statement changes SEVERAL rows at once:
UPDATE room_type SET extra_charge = extra_charge + 50 WHERE extra_charge > 0;
-- M1-V06 | DML verification | Inspect the affected rows at this step.
SELECT room_type_name, extra_charge FROM room_type WHERE extra_charge > 0;

-- U-04 | Track bookings | TWO conditions (AND): pending bookings made
-- before December are confirmed (2 rows affected: bookings 1002 and 1006)
-- M1-V07 | DML verification | Inspect the affected rows at this step.
SELECT booking_id, booking_date, booking_status FROM booking
 WHERE booking_status = 'PENDING' AND booking_date < DATE '2026-12-01';
-- U-04 | Track bookings | TWO conditions (AND): pending bookings made
UPDATE booking SET booking_status = 'CONFIRMED'
 WHERE booking_status = 'PENDING' AND booking_date < DATE '2026-12-01';
-- M1-V08 | DML verification | Inspect the affected rows at this step.
SELECT booking_id, booking_date, booking_status FROM booking
 WHERE booking_date < DATE '2026-12-01';

-- U-05 | Insurance verification | Mark policy INS-TRV-2026-0304 verified
-- after receipt check (1 row affected: N -> Y)
-- M1-V09 | DML verification | Inspect the affected rows at this step.
SELECT insurance_id, policy_no, insurance_verified FROM insurance WHERE insurance_id = 1003;
-- U-05 | Insurance verification | Mark policy INS-TRV-2026-0304 verified
UPDATE insurance SET insurance_verified = 'Y' WHERE insurance_id = 1003;
-- M1-V10 | DML verification | Inspect the affected rows at this step.
SELECT insurance_id, policy_no, insurance_verified FROM insurance WHERE insurance_id = 1003;

-- U-06 | Staff accountability | Record the U-02 price change in the audit
-- log (the manager's "who changed what and when" requirement)
-- U-06 | Staff accountability | Record the U-02 price change in the audit
INSERT INTO audit_log (staff_id, table_name, record_id, column_name, action_type, old_value, new_value)
 VALUES (1000, 'DEPARTURE', '1004', 'PACKAGE_PRICE', 'UPDATE', '2388', '2588');
-- M1-V11 | DML verification | Inspect the affected rows at this step.
SELECT audit_id, staff_id, table_name, record_id, column_name, action_type, old_value, new_value
  FROM audit_log WHERE record_id = '1004';

-- ============ PART 2: DELETE (D-01 to D-04) ==========================

-- D-01 | Simple delete | Remove audit rows for DEPARTURE
-- (before count = 2: the seed row plus the U-06 row; after count = 0)
-- M1-V12 | DML verification | Inspect the affected rows at this step.
SELECT COUNT(*) AS audit_departure_rows FROM audit_log WHERE table_name = 'DEPARTURE';
-- D-01 | Simple delete | Remove audit rows for DEPARTURE
DELETE FROM audit_log WHERE table_name = 'DEPARTURE';
-- M1-V13 | DML verification | Inspect the affected rows at this step.
SELECT COUNT(*) AS audit_departure_rows FROM audit_log WHERE table_name = 'DEPARTURE';

-- D-02 | DELETE blocked by a foreign key | Try to delete customer 1001
-- (Tan Siew Ling). This FAILS ON PURPOSE because her bookings exist.
-- SCREENSHOT the ORA-02292 error - required evidence for the report.
-- M1-V14 | DML verification | Inspect the affected rows at this step.
SELECT customer_id, customer_name FROM customer WHERE customer_id = 1001;
-- Commit the first seven actions before the rollback demonstration.
-- M1-C01 | Transaction control | Preserve the updates and audit changes.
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
-- Expected: ORA-02292: integrity constraint (...FK_PASSENGER_CUSTOMER...)
-- violated - child record found

-- D-03 + D-04 | Correct child-first delete, then ROLLBACK.
-- Run the complete PL/SQL block once.
-- It deletes the child rows first (family members, insurance, passengers,
-- payments, instalment plan, invoice), then the bookings, then the
-- customer - then ROLLBACK undoes all of it so the data stays complete.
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

-- Verify the ROLLBACK restored everything (screenshot each result):
-- M1-V15 | DML verification | Inspect the affected rows at this step.
SELECT customer_id, customer_name FROM customer WHERE customer_id = 1001;
-- M1-V16 | DML verification | Inspect the affected rows at this step.
SELECT booking_id, customer_id, booking_status FROM booking WHERE booking_id IN (1001, 1008);
-- M1-V17 | DML verification | Inspect the affected rows at this step.
SELECT COUNT(*) AS payments_restored FROM payment WHERE booking_id IN (1001, 1008);
-- Expected: customer 1001 back, 2 bookings back, 2 payments back

-- ============ PART 3: SHOW TABLES (evidence for 02_Screenshots/M1) ===
-- One SELECT per table in SQL*Plus.
-- Screenshot each result: TABLE_01_department.png ... TABLE_20_audit_log.png
-- These show the final state of all 20 tables after all DML above.

-- M1-T01 | Table evidence | Display the complete final table.
-- TABLE_01
SELECT * FROM department;
-- M1-T02 | Table evidence | Display the complete final table.
-- TABLE_02
SELECT * FROM staff_role;
-- M1-T03 | Table evidence | Display the complete final table.
-- TABLE_03
SELECT * FROM staff;
-- M1-T04 | Table evidence | Display the complete final table.
-- TABLE_04
SELECT * FROM tour_package;
-- M1-T05 | Table evidence | Display the complete final table.
-- TABLE_05
SELECT * FROM departure;
-- M1-T06 | Table evidence | Display the complete final table.
-- TABLE_06
SELECT * FROM flight;
-- M1-T07 | Table evidence | Display the complete final table.
-- TABLE_07
SELECT * FROM customer;
-- M1-T08 | Table evidence | Display the complete final table.
-- TABLE_08
SELECT * FROM agent;
-- M1-T09 | Table evidence | Display the complete final table.
-- TABLE_09
SELECT * FROM room_type;
-- M1-T10 | Table evidence | Display the complete final table.
-- TABLE_10
SELECT * FROM booking;
-- M1-T11 | Table evidence | Display the complete final table.
-- TABLE_11
SELECT * FROM booking_passenger;
-- M1-T12 | Table evidence | Display the complete final table.
-- TABLE_12
SELECT * FROM payment;
-- M1-T13 | Table evidence | Display the complete final table.
-- TABLE_13
SELECT * FROM instalment_plan;
-- M1-T14 | Table evidence | Display the complete final table.
-- TABLE_14
SELECT * FROM invoice;
-- M1-T15 | Table evidence | Display the complete final table.
-- TABLE_15
SELECT * FROM cancellation_policy;
-- M1-T16 | Table evidence | Display the complete final table.
-- TABLE_16
SELECT * FROM cancellation;
-- M1-T17 | Table evidence | Display the complete final table.
-- TABLE_17
SELECT * FROM refund;
-- M1-T18 | Table evidence | Display the complete final table.
-- TABLE_18
SELECT * FROM insurance;
-- M1-T19 | Table evidence | Display the complete final table.
-- TABLE_19
SELECT * FROM insurance_family_member;
-- M1-T20 | Table evidence | Display the complete final table.
-- TABLE_20
SELECT * FROM audit_log;
