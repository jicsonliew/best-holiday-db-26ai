WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET DEFINE OFF
SET SQLBLANKLINES ON
-- Best Holiday Sdn Bhd | WIA2001 Assignment 2 | Member 1 | Phong Xiao Wei
-- 03_dml_insert.sql : Sample data (INSERT)
-- Run AFTER 01_ddl_create.sql. Insert order: parent tables first.
-- If you run this twice, you will get unique/PK errors (rows already exist).

-- MODULE: STAFF & DEPARTMENT ------------------------------------------------

-- M1-01 | Staff directory | The 4 departments from the interview
-- M1-I001 | department sample data | Insert fictional department record 1 in dependency order.
INSERT INTO department (department_id, department_name) VALUES (1000, 'Account');
-- M1-I002 | department sample data | Insert fictional department record 2 in dependency order.
INSERT INTO department (department_id, department_name) VALUES (1001, 'Operation');
-- M1-I003 | department sample data | Insert fictional department record 3 in dependency order.
INSERT INTO department (department_id, department_name) VALUES (1002, 'Sales');
-- M1-I004 | department sample data | Insert fictional department record 4 in dependency order.
INSERT INTO department (department_id, department_name) VALUES (1003, 'Marketing');

-- M1-02 | Staff access | Roles reflect the manager's controlled-access request
-- M1-I005 | staff_role sample data | Insert fictional staff_role record 5 in dependency order.
INSERT INTO staff_role (role_id, role_name, access_level) VALUES (1000, 'Manager',   'FULL');
-- M1-I006 | staff_role sample data | Insert fictional staff_role record 6 in dependency order.
INSERT INTO staff_role (role_id, role_name, access_level) VALUES (1001, 'Executive', 'EDIT');
-- M1-I007 | staff_role sample data | Insert fictional staff_role record 7 in dependency order.
INSERT INTO staff_role (role_id, role_name, access_level) VALUES (1002, 'Clerk',     'VIEW');

-- M1-03 | Staff directory | 6 staff (password_hash is a placeholder demo value)
-- M1-I008 | staff sample data | Insert fictional staff record 8 in dependency order.
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1000, 1002, 1000, 'Lau Jing Ying',  'jingying', 'demo_hash_1');
-- M1-I009 | staff sample data | Insert fictional staff record 9 in dependency order.
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1001, 1002, 1001, 'Phong Xiao Wei', 'xiaowei',  'demo_hash_2');
-- M1-I010 | staff sample data | Insert fictional staff record 10 in dependency order.
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1002, 1001, 1001, 'Joyce Wong',     'joyce',    'demo_hash_3');
-- M1-I011 | staff sample data | Insert fictional staff record 11 in dependency order.
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1003, 1000, 1001, 'Daniel Goh',     'daniel',   'demo_hash_4');
-- M1-I012 | staff sample data | Insert fictional staff record 12 in dependency order.
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1004, 1003, 1001, 'Liew Jicson',    'jicson',   'demo_hash_5');
-- M1-I013 | staff sample data | Insert fictional staff record 13 in dependency order.
INSERT INTO staff (staff_id, department_id, role_id, staff_name, username, password_hash) VALUES
    (1005, 1002, 1002, 'Tan Mei Ling',   'meiling',  'demo_hash_6');

-- MODULE: TOUR -----------------------------------------------------------------

-- M1-04 | Tour enquiries | 5 overseas full packages per the interview
-- M1-I014 | tour_package sample data | Insert fictional tour_package record 14 in dependency order.
INSERT INTO tour_package (package_id, package_name, destination, itinerary, hotel_name, meals_included) VALUES
    (1000, 'China Golden Route 7D', 'China', 'Beijing - Xian - Shanghai, 7 days, Forbidden City, Terracotta Army, The Bund', 'Grand Metropark Beijing', '3 meals daily');
-- M1-I015 | tour_package sample data | Insert fictional tour_package record 15 in dependency order.
INSERT INTO tour_package (package_id, package_name, destination, itinerary, hotel_name, meals_included) VALUES
    (1001, 'Korea Winter Discovery 6D', 'South Korea', 'Seoul - Nami Island - Ski Resort, 6 days, Gyeongbokgung, ski session', 'Coex InterContinental Seoul', '3 meals daily');
-- M1-I016 | tour_package sample data | Insert fictional tour_package record 16 in dependency order.
INSERT INTO tour_package (package_id, package_name, destination, itinerary, hotel_name, meals_included) VALUES
    (1002, 'Japan Sakura Highlights 8D', 'Japan', 'Tokyo - Mount Fuji - Kyoto - Osaka, 8 days, cherry blossom season', 'Shinagawa Prince Tokyo', '3 meals daily');
-- M1-I017 | tour_package sample data | Insert fictional tour_package record 17 in dependency order.
INSERT INTO tour_package (package_id, package_name, destination, itinerary, hotel_name, meals_included) VALUES
    (1003, 'Vietnam Heritage 5D', 'Vietnam', 'Hanoi - Ha Long Bay cruise, 5 days, limestone karsts, water puppet show', 'Melia Hanoi', 'Breakfast and lunch');
-- M1-I018 | tour_package sample data | Insert fictional tour_package record 18 in dependency order.
INSERT INTO tour_package (package_id, package_name, destination, itinerary, hotel_name, meals_included) VALUES
    (1004, 'Taiwan Leisure 6D', 'Taiwan', 'Taipei - Jiufen - Taroko Gorge, 6 days, night markets, hot springs', 'Palais De Chine Taipei', '3 meals daily');

-- M1-05 | Departure planning | Different dates and prices per departure;
-- tour leader assigned only on CONFIRMED departures (16-pax rule)
-- M1-I019 | departure sample data | Insert fictional departure record 19 in dependency order.
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,

                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1000, 1000, NULL, DATE '2027-02-10', DATE '2027-02-16', 3888.00, 24, 10, 16, 'OPEN');
-- M1-I020 | departure sample data | Insert fictional departure record 20 in dependency order.
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,
                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1001, 1000, 1000, DATE '2027-03-17', DATE '2027-03-23', 3688.00, 24, 10, 16, 'CONFIRMED');
-- M1-I021 | departure sample data | Insert fictional departure record 21 in dependency order.
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,
                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1002, 1001, NULL, DATE '2027-01-12', DATE '2027-01-17', 4288.00, 22, 10, 16, 'OPEN');
-- M1-I022 | departure sample data | Insert fictional departure record 22 in dependency order.
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,
                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1003, 1002, 1000, DATE '2027-04-01', DATE '2027-04-08', 6888.00, 24, 10, 16, 'CONFIRMED');
-- M1-I023 | departure sample data | Insert fictional departure record 23 in dependency order.
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,
                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1004, 1003, NULL, DATE '2027-05-06', DATE '2027-05-10', 2388.00, 20, 10, 16, 'OPEN');
-- M1-I024 | departure sample data | Insert fictional departure record 24 in dependency order.
INSERT INTO departure (departure_id, package_id, tour_leader_id, departure_date, return_date,
                       package_price, maximum_capacity, minimum_group_size, tour_leader_min_size, departure_status) VALUES
    (1005, 1004, NULL, DATE '2026-12-20', DATE '2026-12-25', 2688.00, 22, 10, 16, 'COMPLETED');

-- M1-06 | Flight enquiries | Outbound + return legs per departure
-- M1-I025 | flight sample data | Insert fictional flight record 25 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1000, 1000, 'OUTBOUND', 'MH366',  TIMESTAMP '2027-02-10 09:30:00 +08:00', TIMESTAMP '2027-02-10 16:05:00 +08:00');
-- M1-I026 | flight sample data | Insert fictional flight record 26 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1001, 1000, 'RETURN',   'MH367',  TIMESTAMP '2027-02-16 18:20:00 +08:00', TIMESTAMP '2027-02-17 00:10:00 +08:00');
-- M1-I027 | flight sample data | Insert fictional flight record 27 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1002, 1001, 'OUTBOUND', 'MH366',  TIMESTAMP '2027-03-17 09:30:00 +08:00', TIMESTAMP '2027-03-17 16:05:00 +08:00');
-- M1-I028 | flight sample data | Insert fictional flight record 28 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1003, 1001, 'RETURN',   'MH367',  TIMESTAMP '2027-03-23 18:20:00 +08:00', TIMESTAMP '2027-03-24 00:10:00 +08:00');
-- M1-I029 | flight sample data | Insert fictional flight record 29 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1004, 1002, 'OUTBOUND', 'KE9812', TIMESTAMP '2027-01-12 23:55:00 +08:00', TIMESTAMP '2027-01-13 07:15:00 +09:00');
-- M1-I030 | flight sample data | Insert fictional flight record 30 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1005, 1002, 'RETURN',   'KE9813', TIMESTAMP '2027-01-17 20:40:00 +09:00', TIMESTAMP '2027-01-18 02:30:00 +08:00');
-- M1-I031 | flight sample data | Insert fictional flight record 31 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1006, 1003, 'OUTBOUND', 'NH840',  TIMESTAMP '2027-04-01 08:15:00 +08:00', TIMESTAMP '2027-04-01 15:45:00 +09:00');
-- M1-I032 | flight sample data | Insert fictional flight record 32 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1007, 1003, 'RETURN',   'NH841',  TIMESTAMP '2027-04-08 17:30:00 +09:00', TIMESTAMP '2027-04-08 23:20:00 +08:00');
-- M1-I033 | flight sample data | Insert fictional flight record 33 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1008, 1004, 'OUTBOUND', 'VN680',  TIMESTAMP '2027-05-06 10:10:00 +08:00', TIMESTAMP '2027-05-06 12:15:00 +07:00');
-- M1-I034 | flight sample data | Insert fictional flight record 34 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1009, 1004, 'RETURN',   'VN681',  TIMESTAMP '2027-05-10 15:30:00 +07:00', TIMESTAMP '2027-05-10 19:25:00 +08:00');
-- M1-I035 | flight sample data | Insert fictional flight record 35 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1010, 1005, 'OUTBOUND', 'CI524',  TIMESTAMP '2026-12-20 13:45:00 +08:00', TIMESTAMP '2026-12-20 18:20:00 +08:00');
-- M1-I036 | flight sample data | Insert fictional flight record 36 in dependency order.
INSERT INTO flight (flight_id, departure_id, flight_leg, flight_no, depart_datetime, arrive_datetime) VALUES
    (1011, 1005, 'RETURN',   'CI525',  TIMESTAMP '2026-12-25 21:05:00 +08:00', TIMESTAMP '2026-12-26 01:40:00 +08:00');

-- MODULE: CUSTOMER, AGENT, ROOM TYPE -------------------------------------------

-- M1-07 | Customer records | 10 customers. Wong Kar Kee (1008) has NO booking
-- (for LEFT OUTER JOIN demos); two similar names exist (staff must check IC)
-- M1-I037 | customer sample data | Insert fictional customer record 37 in dependency order.
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1000, 'Lim Ah Chong',   '900101-14-5671', '012-3344551', 'A12345678', DATE '2029-03-15');
-- M1-I038 | customer sample data | Insert fictional customer record 38 in dependency order.
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1001, 'Tan Siew Ling',  '920522-14-7023', '013-5566778', 'B23456789', DATE '2028-11-02');
-- M1-I039 | customer sample data | Insert fictional customer record 39 in dependency order.
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1002, 'Lim Siew Ling',  '940707-14-5589', '017-9988112', 'C34567890', DATE '2030-01-20');
-- M1-I040 | customer sample data | Insert fictional customer record 40 in dependency order.
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1003, 'Muhammad Aiman bin Roslan', '980310-14-3341', '019-2211344', 'D45678901', DATE '2027-06-08');
-- M1-I041 | customer sample data | Insert fictional customer record 41 in dependency order.
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1004, 'Priya Raman',    '950818-14-0092', '016-4433220', 'E56789012', DATE '2029-09-30');
-- M1-I042 | customer sample data | Insert fictional customer record 42 in dependency order.
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1005, 'Chong Wei Lun',  '900226-14-6612', '011-3344556', 'F67890123', DATE '2028-04-17');
-- M1-I043 | customer sample data | Insert fictional customer record 43 in dependency order.
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1006, 'Ng Hui Yin',     '970614-14-2278', '012-7788990', 'G78901234', DATE '2031-02-25');
-- M1-I044 | customer sample data | Insert fictional customer record 44 in dependency order.
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1007, 'Rajesh Kumar',   NULL,             '018-6677002', 'H89012345', DATE '2027-08-12');
-- M1-I045 | customer sample data | Insert fictional customer record 45 in dependency order.
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1008, 'Wong Kar Kee',   '930903-14-8854', '014-1122339', 'I90123456', DATE '2030-07-04');
-- M1-I046 | customer sample data | Insert fictional customer record 46 in dependency order.
INSERT INTO customer (customer_id, customer_name, ic_number, phone_number, passport_number, passport_expiry_date) VALUES
    (1009, 'Farah Izzati binti Omar', '010021-14-0029', '011-4455667', 'J01234567', DATE '2028-12-01');

-- M1-08 | Booking channels | Small agents who pass customers to Best Holiday
-- M1-I047 | agent sample data | Insert fictional agent record 47 in dependency order.
INSERT INTO agent (agent_id, agent_name, contact_number) VALUES
    (1000, 'Sunshine Travel & Tours', '03-7788 2244');
-- M1-I048 | agent sample data | Insert fictional agent record 48 in dependency order.
INSERT INTO agent (agent_id, agent_name, contact_number) VALUES
    (1001, 'M Happy Vacations',       '03-9123 5566');
-- M1-I049 | agent sample data | Insert fictional agent record 49 in dependency order.
INSERT INTO agent (agent_id, agent_name, contact_number) VALUES
    (1002, 'Cuti-Cuti Travel Depot',  '012-334 1188');

-- M1-09 | Room selection | Room types from the interview (Q3.8)
-- M1-I050 | room_type sample data | Insert fictional room_type record 50 in dependency order.
INSERT INTO room_type (room_type_id, room_type_name, description, extra_charge) VALUES
    (1000, 'Twin',   'Two single beds, shared by two travellers', 0.00);
-- M1-I051 | room_type sample data | Insert fictional room_type record 51 in dependency order.
INSERT INTO room_type (room_type_id, room_type_name, description, extra_charge) VALUES
    (1001, 'Double', 'One large bed, shared by two travellers',   0.00);
-- M1-I052 | room_type sample data | Insert fictional room_type record 52 in dependency order.
INSERT INTO room_type (room_type_id, room_type_name, description, extra_charge) VALUES
    (1002, 'Triple', 'Three single beds, shared by three travellers', 150.00);
-- M1-I053 | room_type sample data | Insert fictional room_type record 53 in dependency order.
INSERT INTO room_type (room_type_id, room_type_name, description, extra_charge) VALUES
    (1003, 'Single', 'Stay alone, no sharing', 600.00);

-- MODULE: BOOKING ----------------------------------------------------------------

-- M1-10 | Booking management | 11 bookings in mixed states
-- M1-I054 | booking sample data | Insert fictional booking record 54 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1000, 1000, 1001, 1001, NULL, DATE '2026-11-05', 'CONFIRMED');
-- M1-I055 | booking sample data | Insert fictional booking record 55 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1001, 1001, 1001, 1001, NULL, DATE '2026-11-08', 'CONFIRMED');
-- M1-I056 | booking sample data | Insert fictional booking record 56 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1002, 1003, 1000, 1001, NULL, DATE '2026-11-15', 'PENDING');
-- M1-I057 | booking sample data | Insert fictional booking record 57 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1003, 1004, 1002, 1000, 1000, DATE '2026-10-20', 'CANCELLED');
-- M1-I058 | booking sample data | Insert fictional booking record 58 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1004, 1005, 1003, 1002, NULL, DATE '2026-11-22', 'CONFIRMED');
-- M1-I059 | booking sample data | Insert fictional booking record 59 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1005, 1006, 1003, 1002, 1001, DATE '2026-11-25', 'CONFIRMED');
-- M1-I060 | booking sample data | Insert fictional booking record 60 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1006, 1007, 1001, 1005, NULL, DATE '2026-11-28', 'PENDING');
-- M1-I061 | booking sample data | Insert fictional booking record 61 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1007, 1009, 1001, 1005, 1002, DATE '2026-12-01', 'CONFIRMED');
-- M1-I062 | booking sample data | Insert fictional booking record 62 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1008, 1001, 1003, 1001, NULL, DATE '2026-12-10', 'PENDING');
-- M1-I063 | booking sample data | Insert fictional booking record 63 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1009, 1002, 1005, 1001, NULL, DATE '2026-11-02', 'COMPLETED');
-- M1-I064 | booking sample data | Insert fictional booking record 64 in dependency order.
INSERT INTO booking (booking_id, customer_id, departure_id, staff_id, agent_id, booking_date, booking_status) VALUES
    (1010, 1000, 1005, 1001, NULL, DATE '2026-11-03', 'COMPLETED');

-- M1-11 | Passenger management | Travellers per booking; family groups book
-- several passengers on one booking (price = departure price + room surcharge)
-- M1-I065 | booking_passenger sample data | Insert fictional booking_passenger record 65 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1000, 1000, 1000, 3688.00);
-- M1-I066 | booking_passenger sample data | Insert fictional booking_passenger record 66 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1001, 1001, 1001, 3688.00);
-- M1-I067 | booking_passenger sample data | Insert fictional booking_passenger record 67 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1001, 1002, 1001, 3688.00);
-- M1-I068 | booking_passenger sample data | Insert fictional booking_passenger record 68 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1001, 1006, 1000, 3688.00);
-- M1-I069 | booking_passenger sample data | Insert fictional booking_passenger record 69 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1002, 1003, 1002, 4038.00);
-- M1-I070 | booking_passenger sample data | Insert fictional booking_passenger record 70 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1003, 1004, 1003, 4888.00);
-- M1-I071 | booking_passenger sample data | Insert fictional booking_passenger record 71 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1004, 1005, 1000, 6888.00);
-- M1-I072 | booking_passenger sample data | Insert fictional booking_passenger record 72 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1005, 1006, 1001, 6888.00);
-- M1-I073 | booking_passenger sample data | Insert fictional booking_passenger record 73 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1006, 1007, 1003, 4888.00);
-- M1-I074 | booking_passenger sample data | Insert fictional booking_passenger record 74 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1007, 1009, 1000, 3688.00);
-- M1-I075 | booking_passenger sample data | Insert fictional booking_passenger record 75 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1008, 1001, 1002, 7038.00);
-- M1-I076 | booking_passenger sample data | Insert fictional booking_passenger record 76 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1009, 1002, 1000, 2688.00);
-- M1-I077 | booking_passenger sample data | Insert fictional booking_passenger record 77 in dependency order.
INSERT INTO booking_passenger (booking_id, customer_id, room_type_id, price_at_booking) VALUES
    (1010, 1000, 1001, 2688.00);

-- MODULE: PAYMENT, INSTALMENT, INVOICE ------------------------------------------

-- M1-12 | Payment tracking | Deposits and balances; credit card only at fairs
-- M1-I078 | payment sample data | Insert fictional payment record 78 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1000, 1000, 'RCP-2026-0121', DATE '2026-11-06', 'DEPOSIT', 1000.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');
-- M1-I079 | payment sample data | Insert fictional payment record 79 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1001, 1000, 'RCP-2026-0122', DATE '2026-12-05', 'BALANCE', 2688.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');
-- M1-I080 | payment sample data | Insert fictional payment record 80 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1002, 1001, 'RCP-2026-0125', DATE '2026-11-09', 'DEPOSIT', 1000.00, 'CASH',           'STANDARD',    'CONFIRMED');
-- M1-I081 | payment sample data | Insert fictional payment record 81 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1003, 1002, 'RCP-2026-0130', DATE '2026-11-16', 'DEPOSIT',  500.00, 'BANK_TRANSFER', 'STANDARD',    'PENDING');
-- M1-I082 | payment sample data | Insert fictional payment record 82 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1004, 1003, 'RCP-2026-0108', DATE '2026-10-21', 'DEPOSIT', 1000.00, 'CHEQUE',         'STANDARD',    'VOID');
-- M1-I083 | payment sample data | Insert fictional payment record 83 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1005, 1004, 'RCP-2026-0141', DATE '2026-11-23', 'DEPOSIT', 2000.00, 'CREDIT_CARD',    'TRAVEL_FAIR', 'CONFIRMED');
-- M1-I084 | payment sample data | Insert fictional payment record 84 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1006, 1005, 'RCP-2026-0143', DATE '2026-11-26', 'DEPOSIT', 2000.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');
-- M1-I085 | payment sample data | Insert fictional payment record 85 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1007, 1007, 'RCP-2026-0150', DATE '2026-12-02', 'DEPOSIT', 1000.00, 'CASH',           'STANDARD',    'CONFIRMED');
-- M1-I086 | payment sample data | Insert fictional payment record 86 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1008, 1008, 'RCP-2026-0161', DATE '2026-12-11', 'DEPOSIT',  800.00, 'BANK_TRANSFER', 'STANDARD',    'PENDING');
-- M1-I087 | payment sample data | Insert fictional payment record 87 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1009, 1009, 'RCP-2026-0111', DATE '2026-11-03', 'DEPOSIT', 1000.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');
-- M1-I088 | payment sample data | Insert fictional payment record 88 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1010, 1009, 'RCP-2026-0120', DATE '2026-11-20', 'BALANCE', 1688.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');
-- M1-I089 | payment sample data | Insert fictional payment record 89 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1011, 1010, 'RCP-2026-0112', DATE '2026-11-04', 'DEPOSIT', 1000.00, 'CHEQUE',         'STANDARD',    'CONFIRMED');
-- M1-I090 | payment sample data | Insert fictional payment record 90 in dependency order.
INSERT INTO payment (payment_id, booking_id, receipt_number, payment_date, payment_type,
                     payment_amount, payment_method, payment_context, payment_status) VALUES
    (1012, 1010, 'RCP-2026-0119', DATE '2026-11-19', 'BALANCE', 1688.00, 'BANK_TRANSFER', 'STANDARD',    'CONFIRMED');

-- M1-13 | Instalment approvals | One plan, approved by the manager
-- M1-I091 | instalment_plan sample data | Insert fictional instalment_plan record 91 in dependency order.
INSERT INTO instalment_plan (instalment_plan_id, booking_id, approved_by_staff_id, approval_date,
                             first_instalment_due_date, number_of_instalments, agreed_plan_amount) VALUES
    (1000, 1001, 1000, DATE '2026-11-09', DATE '2026-12-09', 8, 11064.00);

-- M1-14 | Invoice tracking | One invoice per confirmed/completed booking
-- M1-I092 | invoice sample data | Insert fictional invoice record 92 in dependency order.
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0001', 1000, DATE '2026-11-06', 'T&C v2026-08',  3688.00);
-- M1-I093 | invoice sample data | Insert fictional invoice record 93 in dependency order.
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0002', 1001, DATE '2026-11-09', 'T&C v2026-08', 11064.00);
-- M1-I094 | invoice sample data | Insert fictional invoice record 94 in dependency order.
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0003', 1004, DATE '2026-11-23', 'T&C v2026-08',  6888.00);
-- M1-I095 | invoice sample data | Insert fictional invoice record 95 in dependency order.
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0004', 1005, DATE '2026-11-26', 'T&C v2026-08',  6888.00);
-- M1-I096 | invoice sample data | Insert fictional invoice record 96 in dependency order.
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0005', 1009, DATE '2026-11-03', 'T&C v2026-08',  2688.00);
-- M1-I097 | invoice sample data | Insert fictional invoice record 97 in dependency order.
INSERT INTO invoice (invoice_no, booking_id, issue_date, terms_version, invoice_total) VALUES
    ('INV-2026-0006', 1010, DATE '2026-11-04', 'T&C v2026-08',  2688.00);

-- MODULE: CANCELLATION & REFUND ---------------------------------------------------

-- M1-15 | Cancellation policies | Charge rises closer to departure (Q4.7)
-- M1-I098 | cancellation_policy sample data | Insert fictional cancellation_policy record 98 in dependency order.
INSERT INTO cancellation_policy (policy_id, min_days_before_departure, max_days_before_departure, charge_percentage) VALUES
    (1000, 60, NULL, 10.00);
-- M1-I099 | cancellation_policy sample data | Insert fictional cancellation_policy record 99 in dependency order.
INSERT INTO cancellation_policy (policy_id, min_days_before_departure, max_days_before_departure, charge_percentage) VALUES
    (1001, 30,   59, 30.00);
-- M1-I100 | cancellation_policy sample data | Insert fictional cancellation_policy record 100 in dependency order.
INSERT INTO cancellation_policy (policy_id, min_days_before_departure, max_days_before_departure, charge_percentage) VALUES
    (1002, 14,   29, 50.00);
-- M1-I101 | cancellation_policy sample data | Insert fictional cancellation_policy record 101 in dependency order.
INSERT INTO cancellation_policy (policy_id, min_days_before_departure, max_days_before_departure, charge_percentage) VALUES
    (1003,  0,   13, 90.00);

-- M1-16 | Cancellation tracking | Booking 1003 cancelled 52 days before departure
-- M1-I102 | cancellation sample data | Insert fictional cancellation record 102 in dependency order.
INSERT INTO cancellation (cancellation_id, booking_id, policy_id, cancellation_date, cancellation_reason,
                          cancellation_charge, refundable_amount) VALUES
    (1000, 1003, 1000, DATE '2026-11-20', 'Customer decided not to travel; personal reasons', 488.80, 511.20);

-- M1-17 | Refund tracking | Refund letter issued for the cancellation
-- M1-I103 | refund sample data | Insert fictional refund record 103 in dependency order.
INSERT INTO refund (refund_id, cancellation_id, refund_date, refund_amount, refund_letter_no) VALUES
    (1000, 1000, DATE '2026-11-25', 511.20, 'REF-2026-0021');

-- MODULE: INSURANCE ----------------------------------------------------------------

-- M1-18 | Insurance verification | Policies for travellers on confirmed bookings
-- M1-I104 | insurance sample data | Insert fictional insurance record 104 in dependency order.
INSERT INTO insurance (insurance_id, booking_id, customer_id, policy_no, insurance_verified) VALUES
    (1000, 1000, 1000, 'INS-TRV-2026-0301', 'Y');
-- M1-I105 | insurance sample data | Insert fictional insurance record 105 in dependency order.
INSERT INTO insurance (insurance_id, booking_id, customer_id, policy_no, insurance_verified) VALUES
    (1001, 1001, 1001, 'INS-TRV-2026-0302', 'Y');
-- M1-I106 | insurance sample data | Insert fictional insurance record 106 in dependency order.
INSERT INTO insurance (insurance_id, booking_id, customer_id, policy_no, insurance_verified) VALUES
    (1002, 1001, 1002, 'INS-TRV-2026-0303', 'Y');
-- M1-I107 | insurance sample data | Insert fictional insurance record 107 in dependency order.
INSERT INTO insurance (insurance_id, booking_id, customer_id, policy_no, insurance_verified) VALUES
    (1003, 1005, 1006, 'INS-TRV-2026-0304', 'N');
-- M1-I108 | insurance sample data | Insert fictional insurance record 108 in dependency order.
INSERT INTO insurance (insurance_id, booking_id, customer_id, policy_no, insurance_verified) VALUES
    (1004, 1009, 1002, 'INS-TRV-2026-0305', 'Y');

-- M1-19 | Family insurance | Family members covered under policy 1001 (Q4.1)
-- M1-I109 | insurance_family_member sample data | Insert fictional insurance_family_member record 109 in dependency order.
INSERT INTO insurance_family_member (family_member_id, insurance_id, member_name, relationship, passport_number) VALUES
    (1000, 1001, 'Tan Wei Ming', 'Son',    'K12345699');
-- M1-I110 | insurance_family_member sample data | Insert fictional insurance_family_member record 110 in dependency order.
INSERT INTO insurance_family_member (family_member_id, insurance_id, member_name, relationship, passport_number) VALUES
    (1001, 1001, 'Tan Ah Kow',   'Father', 'L12345700');

-- MODULE: AUDIT LOG -----------------------------------------------------------------

-- M1-20 | Staff accountability | Sample audit rows (manager's audit-trail wish)
-- M1-I111 | audit_log sample data | Insert fictional audit_log record 111 in dependency order.
INSERT INTO audit_log (staff_id, table_name, record_id, column_name, action_type, old_value, new_value) VALUES
    (1001, 'DEPARTURE',    '1000', 'DEPARTURE_STATUS', 'UPDATE', 'OPEN',    'CONFIRMED');
-- M1-I112 | audit_log sample data | Insert fictional audit_log record 112 in dependency order.
INSERT INTO audit_log (staff_id, table_name, record_id, column_name, action_type, old_value, new_value) VALUES
    (1001, 'BOOKING',      '1000', 'BOOKING_STATUS',   'UPDATE', 'PENDING', 'CONFIRMED');
-- M1-I113 | audit_log sample data | Insert fictional audit_log record 113 in dependency order.
INSERT INTO audit_log (staff_id, table_name, record_id, column_name, action_type, old_value, new_value) VALUES
    (1000, 'CANCELLATION', '1000', 'REFUNDABLE_AMOUNT','INSERT', NULL,      '511.20');

-- Done: 20 tables filled, 113 rows total. Quick check:
-- M1-V01 | Seed verification | Count rows in every table before committing.
SELECT 'department' AS table_name, COUNT(*) AS rows_loaded FROM department
UNION ALL SELECT 'staff_role',               COUNT(*) FROM staff_role
UNION ALL SELECT 'staff',                    COUNT(*) FROM staff
UNION ALL SELECT 'tour_package',             COUNT(*) FROM tour_package
UNION ALL SELECT 'departure',                COUNT(*) FROM departure
UNION ALL SELECT 'flight',                   COUNT(*) FROM flight
UNION ALL SELECT 'customer',                 COUNT(*) FROM customer
UNION ALL SELECT 'agent',                    COUNT(*) FROM agent
UNION ALL SELECT 'room_type',                COUNT(*) FROM room_type
UNION ALL SELECT 'booking',                  COUNT(*) FROM booking
UNION ALL SELECT 'booking_passenger',        COUNT(*) FROM booking_passenger
UNION ALL SELECT 'payment',                  COUNT(*) FROM payment
UNION ALL SELECT 'instalment_plan',          COUNT(*) FROM instalment_plan
UNION ALL SELECT 'invoice',                  COUNT(*) FROM invoice
UNION ALL SELECT 'cancellation_policy',      COUNT(*) FROM cancellation_policy
UNION ALL SELECT 'cancellation',             COUNT(*) FROM cancellation
UNION ALL SELECT 'refund',                   COUNT(*) FROM refund
UNION ALL SELECT 'insurance',                COUNT(*) FROM insurance
UNION ALL SELECT 'insurance_family_member',  COUNT(*) FROM insurance_family_member
UNION ALL SELECT 'audit_log',                COUNT(*) FROM audit_log;

-- M1-21 | Seed transaction | Persist all 113 rows together.
COMMIT;

-- M1-22 | Auto-generated keys | Synchronise identities after loading explicit IDs.
-- Position the tour_package identity above its seeded keys.
-- M1-ID-tour_package | Generated identifiers | Advance past the largest imported key.
ALTER TABLE tour_package MODIFY (package_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the department identity above its seeded keys.
-- M1-ID-department | Generated identifiers | Advance past the largest imported key.
ALTER TABLE department MODIFY (department_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the staff_role identity above its seeded keys.
-- M1-ID-staff_role | Generated identifiers | Advance past the largest imported key.
ALTER TABLE staff_role MODIFY (role_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the staff identity above its seeded keys.
-- M1-ID-staff | Generated identifiers | Advance past the largest imported key.
ALTER TABLE staff MODIFY (staff_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the departure identity above its seeded keys.
-- M1-ID-departure | Generated identifiers | Advance past the largest imported key.
ALTER TABLE departure MODIFY (departure_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the flight identity above its seeded keys.
-- M1-ID-flight | Generated identifiers | Advance past the largest imported key.
ALTER TABLE flight MODIFY (flight_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the customer identity above its seeded keys.
-- M1-ID-customer | Generated identifiers | Advance past the largest imported key.
ALTER TABLE customer MODIFY (customer_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the agent identity above its seeded keys.
-- M1-ID-agent | Generated identifiers | Advance past the largest imported key.
ALTER TABLE agent MODIFY (agent_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the room_type identity above its seeded keys.
-- M1-ID-room_type | Generated identifiers | Advance past the largest imported key.
ALTER TABLE room_type MODIFY (room_type_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the booking identity above its seeded keys.
-- M1-ID-booking | Generated identifiers | Advance past the largest imported key.
ALTER TABLE booking MODIFY (booking_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the insurance identity above its seeded keys.
-- M1-ID-insurance | Generated identifiers | Advance past the largest imported key.
ALTER TABLE insurance MODIFY (insurance_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the insurance_family_member identity above its seeded keys.
-- M1-ID-insurance_family_member | Generated identifiers | Advance past the largest imported key.
ALTER TABLE insurance_family_member MODIFY (family_member_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the payment identity above its seeded keys.
-- M1-ID-payment | Generated identifiers | Advance past the largest imported key.
ALTER TABLE payment MODIFY (payment_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the instalment_plan identity above its seeded keys.
-- M1-ID-instalment_plan | Generated identifiers | Advance past the largest imported key.
ALTER TABLE instalment_plan MODIFY (instalment_plan_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the cancellation_policy identity above its seeded keys.
-- M1-ID-cancellation_policy | Generated identifiers | Advance past the largest imported key.
ALTER TABLE cancellation_policy MODIFY (policy_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the cancellation identity above its seeded keys.
-- M1-ID-cancellation | Generated identifiers | Advance past the largest imported key.
ALTER TABLE cancellation MODIFY (cancellation_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
-- Position the refund identity above its seeded keys.
-- M1-ID-refund | Generated identifiers | Advance past the largest imported key.
ALTER TABLE refund MODIFY (refund_id GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE));
