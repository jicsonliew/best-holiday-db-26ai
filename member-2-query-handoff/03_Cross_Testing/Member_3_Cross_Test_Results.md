# Member 2 testing Member 3

Oracle AI Database 26ai Free Release 23.26.3.0.0 - Develop, Learn, and Run for Free · BH26_GROUP_TEST / FREEPDB1 · 13/13 passed.

The checks use the clean 113-row seed. The [SQL*Plus results](Oracle_Results.txt) include all returned columns. The [CSV](Member_3_Cross_Test_Results.csv) includes the SQL for each case. Screenshots render the captured SQL and output.

| Test | Action | Expected | Actual | Result |
|---|---|---|---|---|
| [T-J01](Screenshots/T-J01.png) | Every booking matched to its lead customer | 11 rows, one per booking (1000 to 1010) | 1000; 1001; 1002; 1003; 1004; 1005; 1006; 1007; 1008; 1009; 1010 | Pass |
| [T-J02](Screenshots/T-J02.png) | Each booking with its package, destination and travel date | 11 rows by departure date; 1009 and 1010 (Taiwan, 20 Dec 2026) first, 1004, 1005 and 1008 (Japan, 1 Apr 2027) last | 1009; 1010; 1003; 1002; 1000; 1001; 1006; 1007; 1004; 1005; 1008 | Pass |
| [T-J03](Screenshots/T-J03.png) | Traveller list with room type and agreed price | 13 rows, one per traveller; booking 1001 has 3 travellers | 1000 / 1000; 1001 / 1001; 1001 / 1002; 1001 / 1006; 1002 / 1003; 1003 / 1004; 1004 / 1005; 1005 / 1006; 1006 / 1007; 1007 / 1009; 1008 / 1001; 1009 / 1002; 1010 / 1000 | Pass |
| [T-J04](Screenshots/T-J04.png) | LEFT OUTER JOIN finds customers with no booking | 1 row: customer 1008, Wong Kar Kee | 1008 | Pass |
| [T-J05](Screenshots/T-J05.png) | Staff member who handled each booking | 11 rows; 1003 Lau Jing Ying, 1004 and 1005 Joyce Wong, 1006 and 1007 Tan Mei Ling | 1000 / Phong Xiao Wei; 1001 / Phong Xiao Wei; 1002 / Phong Xiao Wei; 1003 / Lau Jing Ying; 1004 / Joyce Wong; 1005 / Joyce Wong; 1006 / Tan Mei Ling; 1007 / Tan Mei Ling; 1008 / Phong Xiao Wei; 1009 / Phong Xiao Wei; 1010 / Phong Xiao Wei | Pass |
| [T-J06](Screenshots/T-J06.png) | Payments with their booking and status | 13 rows; booking 1003 payment VOID, 1002 and 1008 PENDING; booking 1006 not listed (no payment) | 1000 / 1000 / CONFIRMED; 1000 / 1001 / CONFIRMED; 1001 / 1002 / CONFIRMED; 1002 / 1003 / PENDING; 1003 / 1004 / VOID; 1004 / 1005 / CONFIRMED; 1005 / 1006 / CONFIRMED; 1007 / 1007 / CONFIRMED; 1008 / 1008 / PENDING; 1009 / 1009 / CONFIRMED; 1009 / 1010 / CONFIRMED; 1010 / 1011 / CONFIRMED; 1010 / 1012 / CONFIRMED | Pass |
| [T-A01](Screenshots/T-A01.png) | Booking count per customer, including zero | 10 rows; 1000 and 1001 have 2, Wong Kar Kee has 0 (last) | 1000 / 2; 1001 / 2; 1002 / 1; 1003 / 1; 1004 / 1; 1005 / 1; 1006 / 1; 1007 / 1; 1009 / 1; 1008 / 0 | Pass |
| [T-A02](Screenshots/T-A02.png) | Confirmed receipts per package | China 4 payments RM 5,688; Taiwan 4, RM 5,376; Japan 2, RM 4,000; Korea 0; Vietnam 0 | China Golden Route 7D / 4 / 5688; Taiwan Leisure 6D / 4 / 5376; Japan Sakura Highlights 8D / 2 / 4000; Korea Winter Discovery 6D / 0 / 0; Vietnam Heritage 5D / 0 / 0 | Pass |
| [T-A03](Screenshots/T-A03.png) | Average departure price per package | Japan 6888; Korea 4288; China 3788 (2 departures); Taiwan 2688; Vietnam 2388 | Japan Sakura Highlights 8D / 1 / 6888; Korea Winter Discovery 6D / 1 / 4288; China Golden Route 7D / 2 / 3788; Taiwan Leisure 6D / 1 / 2688; Vietnam Heritage 5D / 1 / 2388 | Pass |
| [T-A04](Screenshots/T-A04.png) | Lowest and highest booked price per room type | Twin 2688 to 6888; Double 2688 to 6888; Triple 4038 to 7038; Single 4888 to 4888 | Twin / 2688 / 6888; Double / 2688 / 6888; Triple / 4038 / 7038; Single / 4888 / 4888 | Pass |
| [T-A05](Screenshots/T-A05.png) | HAVING: customers with at least 2 confirmed or completed bookings | 1 row: Lim Ah Chong (1000) with 2 | 1000 / 2 | Pass |
| [T-A05-E](Screenshots/T-A05-E.png) | Edge case: no customer meets the HAVING condition | 0 rows ("no data found") and no error | 0 rows | Pass |
| [T-A02-NULL](Screenshots/T-A02-NULL.png) | NULL receipt in a package sales report | Two confirmed receipts, one missing amount, MYR 500 total. Zero receipts gives MYR 0. | 9001 / 2 / 1 / 500; 9002 / 0 / 0 / 0 | Pass |
