DECLARE
    existing_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO existing_count FROM department;
    IF existing_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20002,'Use a fresh empty Best Holiday schema.');
    END IF;
INSERT INTO department (department_id, department_name) VALUES (1000, 'Account');
INSERT INTO department (department_id, department_name) VALUES (1001, 'Operation');
INSERT INTO department (department_id, department_name) VALUES (1002, 'Sales');
INSERT INTO department (department_id, department_name) VALUES (1003, 'Marketing');

INSERT INTO staff_role (role_id, role_name, access_level) VALUES (1000, 'Manager',   'FULL');
INSERT INTO staff_role (role_id, role_name, access_level) VALUES (1001, 'Executive', 'EDIT');
INSERT INTO staff_role (role_id, role_name, access_level) VALUES (1002, 'Clerk',     'VIEW');

INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1000, 1002, 1000, 'Lau Jing Ying',  'jingying', 'demo_hash_1');
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1001, 1002, 1001, 'Phong Xiao Wei', 'xiaowei',  'demo_hash_2');
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1002, 1001, 1001, 'Joyce Wong',     'joyce',    'demo_hash_3');
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1003, 1000, 1001, 'Daniel Goh',     'daniel',   'demo_hash_4');
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1004, 1003, 1001, 'Liew Jicson',    'jicson',   'demo_hash_5');
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1005, 1002, 1002, 'Tan Mei Ling',   'meiling',  'demo_hash_6');


INSERT INTO tour_package (package_id, package_name, destination, itinerary, hotel_name, meals_included) VALUES
    (1000, 'China Golden Route 7D', 'China', 'Beijing - Xian - Shanghai, 7 days, Forbidden City, Terracotta Army, The Bund', 'Grand Metropark Beijing', '3 meals daily');
INSERT INTO tour_package (package_id, package_name, destination, itinerary, hotel_name, meals_included) VALUES
    (1001, 'Korea Winter Discovery 6D', 'South Korea', 'Seoul - Nami Island - Ski Resort, 6 days, Gyeongbokgung, ski session', 'Coex InterContinental Seoul', '3 meals daily');
INSERT INTO tour_package (package_id, package_name, destination, itinerary, hotel_name, meals_included) VALUES
    (1002, 'Japan Sakura Highlights 8D', 'Japan', 'Tokyo - Mount Fuji - Kyoto - Osaka, 8 days, cherry blossom season', 'Shinagawa Prince Tokyo', '3 meals daily');
INSERT INTO tour_package (package_id, package_name, destination, itinerary, hotel_name, meals_included) VALUES
    (1003, 'Vietnam Heritage 5D', 'Vietnam', 'Hanoi - Ha Long Bay cruise, 5 days, limestone karsts, water puppet show', 'Melia Hanoi', 'Breakfast and lunch');
INSERT INTO tour_package (package_id, package_name, destination, itinerary, hotel_name, meals_included) VALUES
    (1004, 'Taiwan Leisure 6D', 'Taiwan', 'Taipei - Jiufen - Taroko Gorge, 6 days, night markets, hot springs', 'Palais De Chine Taipei', '3 meals daily');

INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,

                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1000, 1000, NULL, DATE '2027-02-10', DATE '2027-02-16', 3888.00, 24, 10, 16, 'OPEN');
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,
                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1001, 1000, 1000, DATE '2027-03-17', DATE '2027-03-23', 3688.00, 24, 10, 16, 'CONFIRMED');
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,
                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1002, 1001, NULL, DATE '2027-01-12', DATE '2027-01-17', 4288.00, 22, 10, 16, 'OPEN');
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,
                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1003, 1002, 1000, DATE '2027-04-01', DATE '2027-04-08', 6888.00, 24, 10, 16, 'CONFIRMED');
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,
                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1004, 1003, NULL, DATE '2027-05-06', DATE '2027-05-10', 2388.00, 20, 10, 16, 'OPEN');
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,
                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1005, 1004, NULL, DATE '2026-12-20', DATE '2026-12-25', 2688.00, 22, 10, 16, 'COMPLETED');

INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1000, 1000, 'OUTBOUND', 'MH366',  TIMESTAMP '2027-02-10 09:30:00 +08:00', TIMESTAMP '2027-02-10 16:05:00 +08:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1001, 1000, 'RETURN',   'MH367',  TIMESTAMP '2027-02-16 18:20:00 +08:00', TIMESTAMP '2027-02-17 00:10:00 +08:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1002, 1001, 'OUTBOUND', 'MH366',  TIMESTAMP '2027-03-17 09:30:00 +08:00', TIMESTAMP '2027-03-17 16:05:00 +08:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1003, 1001, 'RETURN',   'MH367',  TIMESTAMP '2027-03-23 18:20:00 +08:00', TIMESTAMP '2027-03-24 00:10:00 +08:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1004, 1002, 'OUTBOUND', 'KE9812', TIMESTAMP '2027-01-12 23:55:00 +08:00', TIMESTAMP '2027-01-13 07:15:00 +09:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1005, 1002, 'RETURN',   'KE9813', TIMESTAMP '2027-01-17 20:40:00 +09:00', TIMESTAMP '2027-01-18 02:30:00 +08:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1006, 1003, 'OUTBOUND', 'NH840',  TIMESTAMP '2027-04-01 08:15:00 +08:00', TIMESTAMP '2027-04-01 15:45:00 +09:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1007, 1003, 'RETURN',   'NH841',  TIMESTAMP '2027-04-08 17:30:00 +09:00', TIMESTAMP '2027-04-08 23:20:00 +08:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1008, 1004, 'OUTBOUND', 'VN680',  TIMESTAMP '2027-05-06 10:10:00 +08:00', TIMESTAMP '2027-05-06 12:15:00 +07:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1009, 1004, 'RETURN',   'VN681',  TIMESTAMP '2027-05-10 15:30:00 +07:00', TIMESTAMP '2027-05-10 19:25:00 +08:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1010, 1005, 'OUTBOUND', 'CI524',  TIMESTAMP '2026-12-20 13:45:00 +08:00', TIMESTAMP '2026-12-20 18:20:00 +08:00');
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1011, 1005, 'RETURN',   'CI525',  TIMESTAMP '2026-12-25 21:05:00 +08:00', TIMESTAMP '2026-12-26 01:40:00 +08:00');


INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1000, 'Lim Ah Chong',   '900101-14-5671', '012-3344551', 'A12345678', DATE '2029-03-15');
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1001, 'Tan Siew Ling',  '920522-14-7023', '013-5566778', 'B23456789', DATE '2028-11-02');
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1002, 'Lim Siew Ling',  '940707-14-5589', '017-9988112', 'C34567890', DATE '2030-01-20');
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1003, 'Muhammad Aiman bin Roslan', '980310-14-3341', '019-2211344', 'D45678901', DATE '2027-06-08');
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1004, 'Priya Raman',    '950818-14-0092', '016-4433220', 'E56789012', DATE '2029-09-30');
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1005, 'Chong Wei Lun',  '900226-14-6612', '011-3344556', 'F67890123', DATE '2028-04-17');
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1006, 'Ng Hui Yin',     '970614-14-2278', '012-7788990', 'G78901234', DATE '2031-02-25');
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1007, 'Rajesh Kumar',   NULL,             '018-6677002', 'H89012345', DATE '2027-08-12');
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1008, 'Wong Kar Kee',   '930903-14-8854', '014-1122339', 'I90123456', DATE '2030-07-04');
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1009, 'Farah Izzati binti Omar', '010021-14-0029', '011-4455667', 'J01234567', DATE '2028-12-01');

INSERT INTO agent (agent_id, agent_name, contact_number) VALUES
    (1000, 'Sunshine Travel ' || CHR(38) || ' Tours', '03-7788 2244');
INSERT INTO agent (agent_id, agent_name, contact_number) VALUES
    (1001, 'M Happy Vacations',       '03-9123 5566');
INSERT INTO agent (agent_id, agent_name, contact_number) VALUES
    (1002, 'Cuti-Cuti Travel Depot',  '012-334 1188');

INSERT INTO room_type (room_type_id, room_type_name, description, extra_charge) VALUES
    (1000, 'Twin',   'Two single beds, shared by two travellers', 0.00);
INSERT INTO room_type (room_type_id, room_type_name, description, extra_charge) VALUES
    (1001, 'Double', 'One large bed, shared by two travellers',   0.00);
INSERT INTO room_type (room_type_id, room_type_name, description, extra_charge) VALUES
    (1002, 'Triple', 'Three single beds, shared by three travellers', 150.00);
INSERT INTO room_type (room_type_id, room_type_name, description, extra_charge) VALUES
    (1003, 'Single', 'Stay alone, no sharing', 600.00);


INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1000, 1000, 1001, 1001, NULL, DATE '2026-11-05', 'CONFIRMED');
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1001, 1001, 1001, 1001, NULL, DATE '2026-11-08', 'CONFIRMED');
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1002, 1003, 1000, 1001, NULL, DATE '2026-11-15', 'PENDING');
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1003, 1004, 1002, 1000, 1000, DATE '2026-10-20', 'CANCELLED');
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1004, 1005, 1003, 1002, NULL, DATE '2026-11-22', 'CONFIRMED');
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1005, 1006, 1003, 1002, 1001, DATE '2026-11-25', 'CONFIRMED');
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1006, 1007, 1001, 1005, NULL, DATE '2026-11-28', 'PENDING');
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1007, 1009, 1001, 1005, 1002, DATE '2026-12-01', 'CONFIRMED');
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1008, 1001, 1003, 1001, NULL, DATE '2026-12-10', 'PENDING');
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1009, 1002, 1005, 1001, NULL, DATE '2026-11-02', 'COMPLETED');
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1010, 1000, 1005, 1001, NULL, DATE '2026-11-03', 'COMPLETED');

INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1000, 1000, 1000, 3688.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1001, 1001, 1001, 3688.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1001, 1002, 1001, 3688.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1001, 1006, 1000, 3688.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1002, 1003, 1002, 4038.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1003, 1004, 1003, 4888.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1004, 1005, 1000, 6888.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1005, 1006, 1001, 6888.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1006, 1007, 1003, 4888.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1007, 1009, 1000, 3688.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1008, 1001, 1002, 7038.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1009, 1002, 1000, 2688.00);
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1010, 1000, 1001, 2688.00);


INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1000, 1000, 'RCP-2026-0121', DATE '2026-11-06', 'DEPOSIT', 1000.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1001, 1000, 'RCP-2026-0122', DATE '2026-12-05', 'BALANCE', 2688.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1002, 1001, 'RCP-2026-0125', DATE '2026-11-09', 'DEPOSIT', 1000.00, 'CASH',           'STANDARD',    'CONFIRMED');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1003, 1002, 'RCP-2026-0130', DATE '2026-11-16', 'DEPOSIT',  500.00, 'BANK_TRANSFER', 'STANDARD',    'PENDING');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1004, 1003, 'RCP-2026-0108', DATE '2026-10-21', 'DEPOSIT', 1000.00, 'CHEQUE',         'STANDARD',    'VOID');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1005, 1004, 'RCP-2026-0141', DATE '2026-11-23', 'DEPOSIT', 2000.00, 'CREDIT_CARD',    'TRAVEL_FAIR', 'CONFIRMED');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1006, 1005, 'RCP-2026-0143', DATE '2026-11-26', 'DEPOSIT', 2000.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1007, 1007, 'RCP-2026-0150', DATE '2026-12-02', 'DEPOSIT', 1000.00, 'CASH',           'STANDARD',    'CONFIRMED');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1008, 1008, 'RCP-2026-0161', DATE '2026-12-11', 'DEPOSIT',  800.00, 'BANK_TRANSFER', 'STANDARD',    'PENDING');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1009, 1009, 'RCP-2026-0111', DATE '2026-11-03', 'DEPOSIT', 1000.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1010, 1009, 'RCP-2026-0120', DATE '2026-11-20', 'BALANCE', 1688.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1011, 1010, 'RCP-2026-0112', DATE '2026-11-04', 'DEPOSIT', 1000.00, 'CHEQUE',         'STANDARD',    'CONFIRMED');
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1012, 1010, 'RCP-2026-0119', DATE '2026-11-19', 'BALANCE', 1688.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');

INSERT INTO instalment_plan (instalment_plan_id, booking_id, approved_by_staff_id, approval_date,
                             first_instalment_due_date, number_of_instalments, agreed_plan_amount) VALUES
    (1000, 1001, 1000, DATE '2026-11-09', DATE '2026-12-09', 8, 11064.00);

INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0001', 1000, DATE '2026-11-06', 'T' || CHR(38) || 'C v2026-08',  3688.00);
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0002', 1001, DATE '2026-11-09', 'T' || CHR(38) || 'C v2026-08', 11064.00);
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0003', 1004, DATE '2026-11-23', 'T' || CHR(38) || 'C v2026-08',  6888.00);
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0004', 1005, DATE '2026-11-26', 'T' || CHR(38) || 'C v2026-08',  6888.00);
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0005', 1009, DATE '2026-11-03', 'T' || CHR(38) || 'C v2026-08',  2688.00);
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0006', 1010, DATE '2026-11-04', 'T' || CHR(38) || 'C v2026-08',  2688.00);


INSERT INTO cancellation_policy (policy_id, min_days_before_departure, max_days_before_departure, charge_percentage) VALUES
    (1000, 60, NULL, 10.00);
INSERT INTO cancellation_policy (policy_id, min_days_before_departure, max_days_before_departure, charge_percentage) VALUES
    (1001, 30,   59, 30.00);
INSERT INTO cancellation_policy (policy_id, min_days_before_departure, max_days_before_departure, charge_percentage) VALUES
    (1002, 14,   29, 50.00);
INSERT INTO cancellation_policy (policy_id, min_days_before_departure, max_days_before_departure, charge_percentage) VALUES
    (1003,  0,   13, 90.00);

INSERT INTO cancellation (cancellation_id, booking_id, policy_id, cancellation_date, cancellation_reason,
                          cancellation_charge, refundable_amount) VALUES
    (1000, 1003, 1000, DATE '2026-11-20', 'Customer decided not to travel; personal reasons', 488.80, 511.20);

INSERT INTO refund (refund_id, cancellation_id, refund_date, refund_amount, refund_letter_no) VALUES
    (1000, 1000, DATE '2026-11-25', 511.20, 'REF-2026-0021');


INSERT INTO insurance (insurance_id, booking_id, customer_id, policy_no, insurance_verified) VALUES
    (1000, 1000, 1000, 'INS-TRV-2026-0301', 'Y');
INSERT INTO insurance (insurance_id, booking_id, customer_id, policy_no, insurance_verified) VALUES
    (1001, 1001, 1001, 'INS-TRV-2026-0302', 'Y');
INSERT INTO insurance (insurance_id, booking_id, customer_id, policy_no, insurance_verified) VALUES
    (1002, 1001, 1002, 'INS-TRV-2026-0303', 'Y');
INSERT INTO insurance (insurance_id, booking_id, customer_id, policy_no, insurance_verified) VALUES
    (1003, 1005, 1006, 'INS-TRV-2026-0304', 'N');
INSERT INTO insurance (insurance_id, booking_id, customer_id, policy_no, insurance_verified) VALUES
    (1004, 1009, 1002, 'INS-TRV-2026-0305', 'Y');

INSERT INTO insurance_family_member (family_member_id, insurance_id, member_name, relationship, passport_number) VALUES
    (1000, 1001, 'Tan Wei Ming', 'Son',    'K12345699');
INSERT INTO insurance_family_member (family_member_id, insurance_id, member_name, relationship, passport_number) VALUES
    (1001, 1001, 'Tan Ah Kow',   'Father', 'L12345700');


INSERT INTO audit_log (staff_id, table_name, record_id, column_name, action_type, old_value, new_value) VALUES
    (1001, 'DEPARTURE',    '1000', 'DEPARTURE_STATUS', 'UPDATE', 'OPEN',    'CONFIRMED');
INSERT INTO audit_log (staff_id, table_name, record_id, column_name, action_type, old_value, new_value) VALUES
    (1001, 'BOOKING',      '1000', 'BOOKING_STATUS',   'UPDATE', 'PENDING', 'CONFIRMED');
INSERT INTO audit_log (staff_id, table_name, record_id, column_name, action_type, old_value, new_value) VALUES
    (1000, 'CANCELLATION', '1000', 'REFUNDABLE_AMOUNT','INSERT', NULL,      '511.20');


    COMMIT;
EXCEPTION WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END;
/
