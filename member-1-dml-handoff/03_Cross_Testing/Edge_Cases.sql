-- Member 1 cross-test of Member 4. Run against the fresh 113-row seed.
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET SERVEROUTPUT ON
-- M1-X01 | Department names are mandatory.
BEGIN
    INSERT INTO department (department_id,department_name) VALUES (9999,NULL);
    RAISE_APPLICATION_ERROR(-20010,'Unexpected NULL acceptance');
EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -1400 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
SELECT COUNT(*) FROM department WHERE department_id=9999;
-- M1-X02 | Department names must be unique.
BEGIN
    INSERT INTO department (department_id,department_name) VALUES (9999,'Account');
    RAISE_APPLICATION_ERROR(-20010,'Unexpected duplicate acceptance');
EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -1 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
SELECT COUNT(*) FROM department WHERE department_id=9999;
-- M1-X03 | An employee needs a valid department.
BEGIN
    INSERT INTO staff (staff_id,department_id,role_id,staff_name,username,password_hash)
    VALUES (9999,9999,1000,'Test staff','test9999','test');
    RAISE_APPLICATION_ERROR(-20010,'Unexpected orphan acceptance');
EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2291 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
SELECT COUNT(*) FROM staff WHERE staff_id=9999;
-- M1-X04 | A negative package price is invalid.
BEGIN
    UPDATE departure SET package_price=-1 WHERE departure_id=1004;
    RAISE_APPLICATION_ERROR(-20010,'Unexpected negative price acceptance');
EXCEPTION WHEN OTHERS THEN
    IF SQLCODE <> -2290 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
SELECT package_price FROM departure WHERE departure_id=1004;
-- M1-X05 | An automatic key must be outside the seed range.
INSERT INTO department (department_name) VALUES ('Temporary test');
SELECT department_id FROM department WHERE department_name='Temporary test';
ROLLBACK;
SELECT COUNT(*) FROM department WHERE department_name='Temporary test';
