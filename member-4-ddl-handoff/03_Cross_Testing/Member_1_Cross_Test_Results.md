# Member 4 testing Member 1

Oracle AI Database 26ai Free Release 23.26.3.0.0 - Develop, Learn, and Run for Free · BH26_GROUP_TEST / FREEPDB1 · 17/17 passed.

The checks use the clean 113-row seed. The [SQL*Plus results](Oracle_Results.txt) include all returned columns. The [CSV](Member_1_Cross_Test_Results.csv) includes the SQL for each case. Screenshots render the captured SQL and output.

The foreign-key rejection is intentional. The eight child-first deletes remove 15 rows temporarily. The rollback restores them while retaining the earlier committed changes.

| Test | Action | Expected | Actual | Result |
|---|---|---|---|---|
| [U-01](Screenshots/U-01.png) | Customer 1006 phone | 012-7788990 → 012-1234567 (1 affected) | 012-7788990 → 012-1234567 (Rows: 1) | Pass |
| [U-02](Screenshots/U-02.png) | Departure 1004 price (MYR) | 2388 → 2588 (1 affected) | 2388 → 2588 (Rows: 1) | Pass |
| [U-03](Screenshots/U-03.png) | Room surcharges (MYR) | Double=0, Single=600, Triple=150, Twin=0 → Double=0, Single=650, Triple=200, Twin=0 (2 affected) | Double=0, Single=600, Triple=150, Twin=0 → Double=0, Single=650, Triple=200, Twin=0 (Rows: 2) | Pass |
| [U-04](Screenshots/U-04.png) | Pending bookings before December and December control | 1002=PENDING, 1006=PENDING, 1008=PENDING → 1002=CONFIRMED, 1006=CONFIRMED, 1008=PENDING (2 affected) | 1002=PENDING, 1006=PENDING, 1008=PENDING → 1002=CONFIRMED, 1006=CONFIRMED, 1008=PENDING (Rows: 2) | Pass |
| [U-05](Screenshots/U-05.png) | Insurance 1003 verification | N → Y (1 affected) | N → Y (Rows: 1) | Pass |
| [U-06](Screenshots/U-06.png) | Price audit entry (INSERT) | none → 1000 UPDATE 2388 to 2588 (1 affected) | none → 1000 UPDATE 2388 to 2588 (Rows: 1) | Pass |
| [D-01](Screenshots/D-01.png) | Departure audit rows and other audit rows | BOOKING=1000, CANCELLATION=1000, DEPARTURE=1000, DEPARTURE=1004 → BOOKING=1000, CANCELLATION=1000 (2 affected) | BOOKING=1000, CANCELLATION=1000, DEPARTURE=1000, DEPARTURE=1004 → BOOKING=1000, CANCELLATION=1000 (Rows: 2) | Pass |
| [D-02](Screenshots/D-02.png) | Referenced customer 1001 | ORA-02292, customer 1001 retained | 1001 → ORA-02292 → 1001 | Pass |
| [D-03.1](Screenshots/D-03.1.png) | Delete insurance_family_member rows | 2 → 0 (2 affected) | 2 → 0 (Rows: 2) | Pass |
| [D-03.2](Screenshots/D-03.2.png) | Delete insurance rows | 2 → 0 (2 affected) | 2 → 0 (Rows: 2) | Pass |
| [D-03.3](Screenshots/D-03.3.png) | Delete booking_passenger rows | 4 → 0 (4 affected) | 4 → 0 (Rows: 4) | Pass |
| [D-03.4](Screenshots/D-03.4.png) | Delete payment rows | 2 → 0 (2 affected) | 2 → 0 (Rows: 2) | Pass |
| [D-03.5](Screenshots/D-03.5.png) | Delete instalment_plan rows | 1 → 0 (1 affected) | 1 → 0 (Rows: 1) | Pass |
| [D-03.6](Screenshots/D-03.6.png) | Delete invoice rows | 1 → 0 (1 affected) | 1 → 0 (Rows: 1) | Pass |
| [D-03.7](Screenshots/D-03.7.png) | Delete booking rows | 2 → 0 (2 affected) | 2 → 0 (Rows: 2) | Pass |
| [D-03.8](Screenshots/D-03.8.png) | Delete customer rows | 1 → 0 (1 affected) | 1 → 0 (Rows: 1) | Pass |
| [D-04](Screenshots/D-04.png) | Rollback and unmodified block replay | Restore all eight counts and preserve committed changes | insurance_family_member=2, insurance=2, booking_passenger=4, payment=2, instalment_plan=1, invoice=1, booking=2, customer=1 | Pass |
