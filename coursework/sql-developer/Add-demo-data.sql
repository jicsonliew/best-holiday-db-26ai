-- Run once in SQL Developer using Run Script on the original 112-row copy only.
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET SERVEROUTPUT ON
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Best Holiday | Fictional local demonstration extension, batch BH26-DEMO-01
-- Apply once to the 112-row coursework copy after scripts 01, 03 and 04.
-- The script verifies the inserts before committing. Start with no pending changes.
DECLARE
    TYPE name_list IS TABLE OF VARCHAR2(40);
    given_names name_list := name_list('Mei Lin','Jun Hao','Xin Yi','Wei Han','Aina','Sofia',
        'Danish','Ravi','Priya','Arun','Irfan','Hana','Zara','Farid','Yuki','Kiran','Siti','Adam');
    surnames name_list := name_list('Teo','Lee','Wong','Chong','Chan','Tan','Yap','Goh','Ong',
        'Rahman','Abdullah','Ismail','Kumar','Nair','Singh','Ibrahim','Koh','Ng','Chua','Lau',
        'Loh','Mok','Nor','Hamid','Yusof','Yeo','Foo','Tay','Low','Lim','Ho','Sia','Liew','Kwan');
    customer_seq PLS_INTEGER := 0;
    trip_seq PLS_INTEGER := 0;
    booking_seq PLS_INTEGER := 0;
    payment_seq PLS_INTEGER := 0;
    policy_seq PLS_INTEGER := 0;
    bali NUMBER;
    phuket NUMBER;
    hokkaido NUMBER;
    melbourne NUMBER;
    lanka NUMBER;
    agency_a NUMBER;
    agency_b NUMBER;
    unused_id NUMBER;
    count_found NUMBER;
    start_rows NUMBER;
    total_rows NUMBER;
    new_tables NUMBER;
    TYPE counts IS TABLE OF NUMBER INDEX BY VARCHAR2(128);
    baseline counts;

    PROCEDURE require_ok(condition BOOLEAN, message VARCHAR2) IS
    BEGIN
        IF condition IS NULL OR NOT condition THEN
            RAISE_APPLICATION_ERROR(-20040,message);
        END IF;
    END;

    PROCEDURE audit_entry(actor NUMBER, entity VARCHAR2, entity_id NUMBER,
                          field_name VARCHAR2, field_value VARCHAR2, event_day DATE) IS
    BEGIN
        INSERT INTO audit_log(staff_id,table_name,record_id,column_name,action_type,new_value,action_datetime)
        VALUES (actor,entity,TO_CHAR(entity_id),field_name,'INSERT',field_value,
                FROM_TZ(CAST(event_day AS TIMESTAMP) + INTERVAL '10' HOUR,'+08:00'));
    END;

    PROCEDURE add_trip(title VARCHAR2, place VARCHAR2, itinerary_text VARCHAR2,
                       hotel VARCHAR2, leaving DATE, duration_days NUMBER, amount NUMBER,
                       state_name VARCHAR2, leader NUMBER, trip_id OUT NUMBER) IS
        package_key NUMBER;
        returning_on DATE := leaving + duration_days - 1;
    BEGIN
        trip_seq := trip_seq + 1;
        INSERT INTO tour_package(package_name,destination,itinerary,hotel_name,meals_included,
                                 air_ticket_included,admission_included)
        VALUES (title,place,itinerary_text,hotel,'Three meals daily','Y','Y')
        RETURNING package_id INTO package_key;
        INSERT INTO departure(package_id,tour_leader_id,departure_date,return_date,package_price,
                              maximum_capacity,minimum_group_size,tour_leader_min_size,departure_status)
        VALUES (package_key,leader,leaving,returning_on,amount,24,10,16,state_name)
        RETURNING departure_id INTO trip_id;
        INSERT INTO flight(departure_id,flight_leg,flight_no,depart_datetime,arrive_datetime)
        VALUES (trip_id,'OUTBOUND','BH'||TO_CHAR(800+trip_seq),
                FROM_TZ(CAST(leaving AS TIMESTAMP) + INTERVAL '8' HOUR,'+08:00'),
                FROM_TZ(CAST(leaving AS TIMESTAMP) + INTERVAL '14' HOUR,'+08:00'));
        INSERT INTO flight(departure_id,flight_leg,flight_no,depart_datetime,arrive_datetime)
        VALUES (trip_id,'RETURN','BH'||TO_CHAR(900+trip_seq),
                FROM_TZ(CAST(returning_on AS TIMESTAMP) + INTERVAL '12' HOUR,'+08:00'),
                FROM_TZ(CAST(returning_on AS TIMESTAMP) + INTERVAL '18' HOUR,'+08:00'));
        audit_entry(1002,'DEPARTURE',trip_id,'PACKAGE_PRICE',TO_CHAR(amount),DATE '2026-08-01');
    END;

    FUNCTION add_customer(family NUMBER) RETURN NUMBER IS
        key_id NUMBER;
        full_name VARCHAR2(120);
    BEGIN
        customer_seq := customer_seq + 1;
        full_name := surnames(family) || ' ' || given_names(MOD(customer_seq-1,given_names.COUNT)+1);
        INSERT INTO customer(customer_name,ic_number,phone_number,passport_number,passport_expiry_date)
        VALUES (full_name,'DEMO-IC-'||TO_CHAR(customer_seq,'FM000'),
                '+60 000 000 '||TO_CHAR(customer_seq,'FM0000'),
                'DEMO-P-'||TO_CHAR(customer_seq,'FM000'), DATE '2032-01-01' + 13*customer_seq)
        RETURNING customer_id INTO key_id;
        RETURN key_id;
    END;

    PROCEDURE reserve(trip_id NUMBER, size_of_party NUMBER, booked DATE,
                      state_name VARCHAR2, payment_mode VARCHAR2, room_id NUMBER,
                      agent_key NUMBER DEFAULT NULL, cancelled_on DATE DEFAULT NULL,
                      reason_text VARCHAR2 DEFAULT NULL) IS
        TYPE ids IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
        travellers ids;
        booking_key NUMBER;
        price NUMBER;
        total_price NUMBER;
        depart_on DATE;
        group_status VARCHAR2(20);
        policy_key NUMBER;
        percentage NUMBER;
        cancellation_key NUMBER;
        refund_key NUMBER;
        charge NUMBER;
        amount_due NUMBER;
        policy_record NUMBER;
        plan_key NUMBER;
        deposit_amt NUMBER := 1000;
        sales_agent NUMBER;
        payment_method VARCHAR2(20);
        approved_on DATE;
        first_due DATE;
        instalment NUMBER;
        paid_installments NUMBER;
        invoice_key VARCHAR2(40);
        PROCEDURE receipt(kind VARCHAR2, value_amt NUMBER, received_at DATE,
                          txn_status VARCHAR2 DEFAULT 'CONFIRMED',
                          method_name VARCHAR2 DEFAULT 'BANK_TRANSFER') IS
        BEGIN
            payment_seq := payment_seq + 1;
            INSERT INTO payment(booking_id,receipt_number,payment_date,payment_type,payment_amount,
                                payment_method,payment_context,payment_status)
            VALUES (booking_key,CASE WHEN txn_status='CONFIRMED' THEN 'BH26-DEMO-R-'||TO_CHAR(payment_seq,'FM000') END,
                    received_at,kind,value_amt,method_name,
                    CASE WHEN method_name='CREDIT_CARD' THEN 'TRAVEL_FAIR' ELSE 'STANDARD' END,txn_status);
        END;
    BEGIN
        booking_seq := booking_seq + 1;
        -- Illustrative deposits vary by booking. These are sample amounts, not minimums.
        deposit_amt := CASE MOD(booking_seq,3) WHEN 0 THEN 1200 WHEN 1 THEN 1000 ELSE 1500 END;
        SELECT d.package_price + r.extra_charge, d.departure_date, d.departure_status
        INTO price, depart_on, group_status
        FROM departure d CROSS JOIN room_type r
        WHERE d.departure_id=trip_id AND r.room_type_id=room_id;
        require_ok(booked < depart_on,'Booking must precede departure');
        total_price := size_of_party * price;
        FOR i IN 1..size_of_party LOOP
            travellers(i) := add_customer(booking_seq);
        END LOOP;
        sales_agent := CASE WHEN MOD(booking_seq,2)=0 THEN 1001 ELSE 1005 END;
        INSERT INTO booking(customer_id,departure_id,staff_id,agent_id,booking_date,booking_status)
        VALUES (travellers(1),trip_id,sales_agent,agent_key,booked,state_name)
        RETURNING booking_id INTO booking_key;
        FOR i IN 1..size_of_party LOOP
            INSERT INTO booking_passenger(booking_id,customer_id,room_type_id,price_at_booking)
            VALUES (booking_key,travellers(i),room_id,price);
        END LOOP;
        audit_entry(sales_agent,'BOOKING',booking_key,'BOOKING_STATUS',state_name,booked);
        IF payment_mode='RETRY' THEN
            receipt('DEPOSIT',deposit_amt,booked,'FAILED');
        END IF;
        payment_method := CASE MOD(booking_seq,4) WHEN 0 THEN 'CREDIT_CARD' WHEN 1 THEN 'CASH'
                          WHEN 2 THEN 'CHEQUE' ELSE 'BANK_TRANSFER' END;
        receipt('DEPOSIT',deposit_amt,booked+1,
                CASE WHEN payment_mode='PENDING' THEN 'PENDING' ELSE 'CONFIRMED' END,payment_method);
        IF payment_mode='PENDING' THEN RETURN; END IF;
        IF state_name='CANCELLED' THEN
            SELECT policy_id, charge_percentage INTO policy_key, percentage
            FROM cancellation_policy
            WHERE depart_on-cancelled_on BETWEEN min_days_before_departure
                  AND NVL(max_days_before_departure,99999);
            require_ok(cancelled_on>booked+1 AND cancelled_on<depart_on,'Invalid cancellation date');
            charge := ROUND(deposit_amt*percentage/100,2);
            INSERT INTO cancellation(booking_id,policy_id,cancellation_date,cancellation_reason,
                                     cancellation_charge,refundable_amount)
            VALUES (booking_key,policy_key,cancelled_on,reason_text,charge,deposit_amt-charge)
            RETURNING cancellation_id INTO cancellation_key;
            INSERT INTO refund(cancellation_id,refund_date,refund_amount,refund_letter_no)
            VALUES (cancellation_key,cancelled_on+2,deposit_amt-charge,'BH26-DEMO-L-'||TO_CHAR(booking_seq,'FM000'))
            RETURNING refund_id INTO refund_key;
            audit_entry(1003,'CANCELLATION',cancellation_key,'REFUNDABLE_AMOUNT',TO_CHAR(deposit_amt-charge),cancelled_on);
            audit_entry(1003,'REFUND',refund_key,'REFUND_AMOUNT',TO_CHAR(deposit_amt-charge),cancelled_on+2);
            RETURN;
        END IF;
        invoice_key := 'BH26-DEMO-I-'||TO_CHAR(booking_seq,'FM000');
        INSERT INTO invoice(invoice_no,booking_id,issue_date,terms_version,invoice_total)
        VALUES (invoice_key,booking_key,booked+1,'T&C v2026-08',total_price);
        IF payment_mode='PAID' THEN
            require_ok(group_status IN ('CONFIRMED','COMPLETED'),'Balance payment before group confirmation');
            receipt('BALANCE',total_price-deposit_amt,booked+20);
        ELSIF payment_mode='PLAN' THEN
            approved_on := booked+2;
            first_due := ADD_MONTHS(approved_on,1);
            amount_due := total_price-deposit_amt;
            INSERT INTO instalment_plan(booking_id,approved_by_staff_id,approval_date,
                                        first_instalment_due_date,number_of_instalments,agreed_plan_amount)
            VALUES (booking_key,1000,approved_on,first_due,3,amount_due)
            RETURNING instalment_plan_id INTO plan_key;
            instalment := ROUND(amount_due/3,2);
            paid_installments := CASE WHEN ADD_MONTHS(first_due,1)<=DATE '2026-12-29' THEN 2 ELSE 1 END;
            FOR m IN 1..paid_installments LOOP
                receipt('INSTALMENT',instalment,ADD_MONTHS(first_due,m-1));
            END LOOP;
            audit_entry(1000,'INSTALMENT_PLAN',plan_key,'AGREED_PLAN_AMOUNT',TO_CHAR(amount_due),approved_on);
        END IF;
        FOR i IN 1..size_of_party LOOP
            policy_seq := policy_seq+1;
            INSERT INTO insurance(booking_id,customer_id,policy_no,insurance_verified)
            VALUES (booking_key,travellers(i),'BH26-DEMO-POL-'||TO_CHAR(policy_seq,'FM000'),
                    CASE WHEN state_name='PENDING' THEN 'N' ELSE 'Y' END)
            RETURNING insurance_id INTO policy_record;
            IF i=1 AND MOD(booking_seq,3)=0 THEN
                INSERT INTO insurance_family_member(insurance_id,member_name,relationship,passport_number)
                VALUES (policy_record,surnames(booking_seq)||' Jia Ren','Child','DEMO-F-'||TO_CHAR(booking_seq,'FM000'));
            END IF;
        END LOOP;
    END;

    PROCEDURE check_groups IS
        actual_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO actual_count FROM vw_departure_seats v
        JOIN departure d ON d.departure_id=v.departure_id
        WHERE v.seats_left<0 OR
              (v.departure_status IN ('CONFIRMED','COMPLETED') AND v.seats_booked<d.minimum_group_size)
              OR (v.seats_booked>=d.tour_leader_min_size AND d.tour_leader_id IS NULL);
        require_ok(actual_count=0,'A group violates capacity, minimum size or leader requirements');
    END;
BEGIN
    SAVEPOINT before_expansion;
    require_ok(USER IN ('BH26_COURSEWORK','BH26_VIDEO','BH26_GROUP_TEST') AND SYS_CONTEXT('USERENV','CURRENT_SCHEMA')=USER
               AND SYS_CONTEXT('USERENV','CON_NAME')='FREEPDB1','Use a permitted coursework or video schema in FREEPDB1');
    SELECT COUNT(*) INTO count_found FROM customer WHERE passport_number LIKE 'DEMO-P-%';
    require_ok(count_found=0,'The demonstration extension already exists');
    start_rows:=0;
    FOR t IN (SELECT table_name FROM user_tables) LOOP
        EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM '||DBMS_ASSERT.SIMPLE_SQL_NAME(t.table_name) INTO count_found;
        baseline(t.table_name):=count_found;
        start_rows:=start_rows+count_found;
    END LOOP;
    require_ok(baseline.COUNT=20 AND start_rows=112 AND baseline('BOOKING')=11,'Expected the 112-row coursework baseline');
    SELECT COUNT(*) INTO count_found FROM departure WHERE departure_id=1004 AND package_price=2588;
    require_ok(count_found=1,'Expected the post-update departure price');
    INSERT INTO agent(agent_name,contact_number) VALUES ('Maple Horizon Travel','+60 000 000 0101') RETURNING agent_id INTO agency_a;
    INSERT INTO agent(agent_name,contact_number) VALUES ('Blue Bay Holidays','+60 000 000 0102') RETURNING agent_id INTO agency_b;
    add_trip('Bali Culture 6D','Indonesia','Ubud, temples and coastal villages','Ubud Garden Hotel',DATE '2027-06-20',6,3390,'CONFIRMED',NULL,bali);
    add_trip('Phuket Coastal Escape 5D','Thailand','Old town, beaches and island cruise','Andaman Bay Hotel',DATE '2027-07-15',5,3790,'OPEN',NULL,phuket);
    add_trip('Hokkaido Summer 8D','Japan','Sapporo, Otaru and Furano','Sapporo Park Hotel',DATE '2027-09-16',8,5790,'CONFIRMED',1002,hokkaido);
    add_trip('Melbourne Discovery 7D','Australia','City walk, Great Ocean Road and wildlife park','Yarra View Hotel',DATE '2027-10-17',7,5290,'OPEN',NULL,melbourne);
    add_trip('Sri Lanka Heritage 6D','Sri Lanka','Colombo, Kandy and Sigiriya','Kandy Lake Hotel',DATE '2027-08-23',6,3290,'OPEN',NULL,lanka);

    -- Complete the existing China, Japan and Taiwan group rosters.
    reserve(1001,2,DATE '2026-11-03','CONFIRMED','PLAN',1000,agency_a);
    reserve(1001,2,DATE '2026-11-06','CONFIRMED','PAID',1001);
    reserve(1003,3,DATE '2026-10-02','CONFIRMED','PLAN',1002);
    reserve(1003,2,DATE '2026-11-07','CONFIRMED','PLAN',1001,agency_b);
    reserve(1003,2,DATE '2026-11-10','CONFIRMED','PAID',1000);
    reserve(1005,3,DATE '2026-10-05','COMPLETED','PAID',1002);
    reserve(1005,3,DATE '2026-10-08','COMPLETED','PAID',1002,agency_a);
    reserve(1005,2,DATE '2026-10-12','COMPLETED','PAID',1001);
    -- New groups reach the 10-person minimum and 16-person leader threshold.
    reserve(bali,2,DATE '2026-10-03','CONFIRMED','PLAN',1000);
    reserve(bali,2,DATE '2026-11-01','CONFIRMED','PAID',1001);
    reserve(bali,3,DATE '2026-11-10','CONFIRMED','DEPOSIT',1002,agency_b);
    reserve(bali,3,DATE '2026-11-15','CONFIRMED','DEPOSIT',1002);
    reserve(hokkaido,2,DATE '2026-10-10','CONFIRMED','PLAN',1000);
    reserve(hokkaido,2,DATE '2026-11-01','CONFIRMED','DEPOSIT',1001);
    reserve(hokkaido,2,DATE '2026-11-05','CONFIRMED','PAID',1000,agency_a);
    reserve(hokkaido,2,DATE '2026-11-08','CONFIRMED','DEPOSIT',1001);
    reserve(hokkaido,3,DATE '2026-11-11','CONFIRMED','DEPOSIT',1002);
    reserve(hokkaido,3,DATE '2026-11-12','CONFIRMED','PAID',1002,agency_b);
    reserve(hokkaido,2,DATE '2026-11-15','CONFIRMED','DEPOSIT',1000);
    -- Future open departures have a mix of deposits, a failed attempt and pending receipts.
    reserve(phuket,2,DATE '2026-12-09','PENDING','RETRY',1000);
    reserve(phuket,2,DATE '2026-12-10','PENDING','PENDING',1001,agency_a);
    reserve(melbourne,1,DATE '2026-12-16','PENDING','DEPOSIT',1003);
    reserve(melbourne,1,DATE '2026-12-17','PENDING','PENDING',1003);
    reserve(lanka,3,DATE '2026-12-18','PENDING','DEPOSIT',1002,agency_b);
    -- Exercise all four policy windows without changing the original cancellation.
    reserve(1004,1,DATE '2026-10-15','CANCELLED','DEPOSIT',1003,NULL,DATE '2026-12-10','Travel dates changed');
    reserve(1000,2,DATE '2026-10-20','CANCELLED','DEPOSIT',1000,NULL,DATE '2026-12-22','Work schedule changed');
    reserve(1002,2,DATE '2026-10-22','CANCELLED','DEPOSIT',1001,NULL,DATE '2026-12-17','Family commitment');
    reserve(1005,1,DATE '2026-11-01','CANCELLED','DEPOSIT',1003,NULL,DATE '2026-12-12','Customer unable to travel');
    unused_id:=add_customer(29);
    unused_id:=add_customer(30);
    check_groups;
    SELECT COUNT(*) INTO count_found FROM (SELECT b.booking_id FROM booking b JOIN booking_passenger bp ON bp.booking_id=b.booking_id
        JOIN invoice i ON i.booking_id=b.booking_id WHERE i.invoice_no LIKE 'BH26-DEMO-I-%'
        GROUP BY b.booking_id,i.invoice_total HAVING SUM(bp.price_at_booking)<>i.invoice_total);
    require_ok(count_found=0,'Invoice does not match the passenger prices');
    SELECT COUNT(*) INTO count_found FROM booking b WHERE b.booking_id IN
       (SELECT booking_id FROM booking_passenger WHERE customer_id IN (SELECT customer_id FROM customer WHERE passport_number LIKE 'DEMO-P-%'))
       AND NOT EXISTS (SELECT 1 FROM booking_passenger bp WHERE bp.booking_id=b.booking_id AND bp.customer_id=b.customer_id);
    require_ok(count_found=0,'A lead customer is missing from the passenger list');
    SELECT COUNT(*) INTO count_found FROM refund r JOIN cancellation c ON c.cancellation_id=r.cancellation_id
        JOIN booking b ON b.booking_id=c.booking_id JOIN departure d ON d.departure_id=b.departure_id
        JOIN cancellation_policy cp ON cp.policy_id=c.policy_id
        WHERE r.refund_letter_no LIKE 'BH26-DEMO-L-%' AND
        (r.refund_amount<>c.refundable_amount OR c.cancellation_charge+c.refundable_amount<>
         (SELECT SUM(payment_amount) FROM payment p WHERE p.booking_id=b.booking_id AND p.payment_status='CONFIRMED')
         OR d.departure_date-c.cancellation_date NOT BETWEEN cp.min_days_before_departure AND NVL(cp.max_days_before_departure,99999)
         OR r.refund_date<c.cancellation_date OR r.refund_date>DATE '2026-12-29' OR b.booking_status<>'CANCELLED');
    require_ok(count_found=0,'Incorrect cancellation or refund');
    SELECT COUNT(*) INTO count_found FROM payment p JOIN booking b ON b.booking_id=p.booking_id
      JOIN departure d ON d.departure_id=b.departure_id JOIN customer c ON c.customer_id=b.customer_id
      WHERE c.passport_number LIKE 'DEMO-P-%' AND
            (p.payment_date < b.booking_date OR p.payment_date > d.departure_date OR p.payment_date > DATE '2026-12-29'
             OR (p.payment_status='CONFIRMED' AND p.receipt_number IS NULL)
             OR (p.payment_type='BALANCE' AND d.departure_status NOT IN ('CONFIRMED','COMPLETED')));
    require_ok(count_found=0,'Invalid payment date, receipt or group status');
    SELECT COUNT(*) INTO count_found FROM (
        SELECT b.booking_id, b.booking_status, i.invoice_total,
               SUM(CASE WHEN p.payment_status='CONFIRMED' THEN p.payment_amount ELSE 0 END) AS paid,
               SUM(CASE WHEN p.payment_status='CONFIRMED' AND p.payment_type='DEPOSIT' THEN 1 ELSE 0 END) AS deposits
        FROM booking b JOIN invoice i ON i.booking_id=b.booking_id
        JOIN payment p ON p.booking_id=b.booking_id WHERE i.invoice_no LIKE 'BH26-DEMO-I-%'
        GROUP BY b.booking_id, b.booking_status, i.invoice_total
    ) WHERE paid>invoice_total OR deposits<>1 OR (booking_status='COMPLETED' AND paid<>invoice_total);
    require_ok(count_found=0,'Invalid deposit or invoice balance');
    SELECT COUNT(*) INTO count_found FROM instalment_plan ip JOIN invoice i ON i.booking_id=ip.booking_id
      JOIN staff s ON s.staff_id=ip.approved_by_staff_id JOIN staff_role sr ON sr.role_id=s.role_id
      WHERE i.invoice_no LIKE 'BH26-DEMO-I-%' AND
      (sr.role_name<>'Manager' OR ip.agreed_plan_amount<>(i.invoice_total-
        (SELECT SUM(payment_amount) FROM payment WHERE booking_id=ip.booking_id AND payment_type='DEPOSIT' AND payment_status='CONFIRMED'))
       OR ip.agreed_plan_amount<(SELECT SUM(payment_amount) FROM payment WHERE booking_id=ip.booking_id AND payment_type='INSTALMENT' AND payment_status='CONFIRMED'));
    require_ok(count_found=0,'Invalid approved instalment plan');
    SELECT COUNT(*) INTO count_found FROM customer c JOIN booking_passenger bp ON bp.customer_id=c.customer_id
      JOIN booking b ON b.booking_id=bp.booking_id JOIN departure d ON d.departure_id=b.departure_id
      WHERE c.passport_number LIKE 'DEMO-P-%' AND c.passport_expiry_date<=d.return_date;
    require_ok(count_found=0,'Passport expires before return');
    require_ok(booking_seq=28 AND customer_seq=62 AND trip_seq=5,'Unexpected number of new records');
    total_rows:=0;
    new_tables:=0;
    FOR t IN (SELECT table_name FROM user_tables) LOOP
        EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM '||DBMS_ASSERT.SIMPLE_SQL_NAME(t.table_name) INTO count_found;
        require_ok(count_found>=baseline(t.table_name),'Unexpected row loss');
        total_rows:=total_rows+count_found;
        IF count_found>baseline(t.table_name) THEN new_tables:=new_tables+1; END IF;
    END LOOP;
    require_ok(total_rows=468 AND new_tables=15,'Unexpected total rows or changed tables');
    DBMS_OUTPUT.PUT_LINE('Added '||(total_rows-start_rows)||' fictional rows across '||new_tables||' tables. Total rows: '||total_rows);
EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO before_expansion;
    RAISE;
END;
/
COMMIT;
