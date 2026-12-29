-- Run with F5 outside recording. The DDL commits the price change.
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
DECLARE
    remarks_count NUMBER;
    demo_count NUMBER;
BEGIN
    IF USER <> 'BH26_VIDEO' OR SYS_CONTEXT('USERENV','CURRENT_SCHEMA') <> USER
       OR SYS_CONTEXT('USERENV','CON_NAME') <> 'FREEPDB1' THEN
        RAISE_APPLICATION_ERROR(-20042, 'Reset is only for BH26_VIDEO in FREEPDB1');
    END IF;
    SELECT COUNT(*) INTO demo_count FROM booking;
    IF demo_count <> 39 THEN
        RAISE_APPLICATION_ERROR(-20043, 'Expected 39 demo bookings');
    END IF;
    SELECT COUNT(*) INTO remarks_count FROM user_tab_columns
    WHERE table_name = 'BOOKING' AND column_name = 'REMARKS';
    UPDATE departure SET package_price = 2388 WHERE departure_id = 1004
      AND package_price IN (2388,2588);
    IF SQL%ROWCOUNT <> 1 THEN
        RAISE_APPLICATION_ERROR(-20044, 'Unexpected departure 1004 price');
    END IF;
    IF remarks_count = 1 THEN
        EXECUTE IMMEDIATE 'ALTER TABLE booking DROP COLUMN remarks';
    END IF;
END;
/
COMMIT;
SELECT departure_id, package_price FROM departure WHERE departure_id = 1004;
