# Member 3 testing Member 2

Oracle AI Database 26ai Free Release 23.26.3.0.0 - Develop, Learn, and Run for Free · BH26_GROUP_TEST / FREEPDB1 · 25/25 passed.

The checks use the clean 113-row seed. The [SQL*Plus results](Oracle_Results.txt) include all returned columns. The [CSV](Member_2_Cross_Test_Results.csv) includes the SQL for each case. Screenshots render the captured SQL and output.

The three date tests include midnight on the opening day and noon on the closing day. The revised filters include both.

| Test | Action | Expected | Actual | Result |
|---|---|---|---|---|
| [M3-X01](Screenshots/M3-X01.png) | Customer names starting with Lim | Customer IDs 1000, 1002, in name order | 1000; 1002 | Pass |
| [M3-X02](Screenshots/M3-X02.png) | Case-insensitive Japan package search | Package 1002, Japan Sakura Highlights 8D | 1002 / Japan Sakura Highlights 8D | Pass |
| [M3-X03](Screenshots/M3-X03.png) | Departures in Jan–Mar 2027 | Departure IDs 1002, 1000, 1001 in travel-date order | 1002; 1000; 1001 | Pass |
| [M3-X04](Screenshots/M3-X04.png) | Open China or South Korea departures at RM 4,500 or less | 1000 at RM 3,888, then 1002 at RM 4,288 | 1000 / 3888; 1002 / 4288 | Pass |
| [M3-X05](Screenshots/M3-X05.png) | November 2026 pending bookings | 1002 (15 Nov), 1006 (28 Nov) | 1002; 1006 | Pass |
| [M3-X06](Screenshots/M3-X06.png) | Pending or failed payments of at least RM 500 | Payment 1003 at RM 500 and 1008 at RM 800, both pending | 1003 / 500 / PENDING; 1008 / 800 / PENDING | Pass |
| [M3-X07](Screenshots/M3-X07.png) | Passports expiring in 2027 | 1003 (8 Jun), then 1007 (12 Aug) | 1003; 1007 | Pass |
| [M3-X08](Screenshots/M3-X08.png) | Lead customers on confirmed departures | Customers 1000, 1001, 1005, 1006, 1007, 1009 from departures 1001 and 1003 | 1000; 1001; 1005; 1006; 1007; 1009 | Pass |
| [M3-X09](Screenshots/M3-X09.png) | Customers absent from the passenger list | Customer 1008 only | 1008 | Pass |
| [M3-X10](Screenshots/M3-X10.png) | Confirmed or completed bookings without an invoice | Booking 1007 only | 1007 | Pass |
| [M3-X11](Screenshots/M3-X11.png) | Bookings with unverified insurance | Booking 1005 only | 1005 | Pass |
| [M3-X12](Screenshots/M3-X12.png) | Departure prices above the seed average of RM 3,971.33 | 1003 at RM 6,888, then 1002 at RM 4,288 | 1003 / 6888; 1002 / 4288 | Pass |
| [M3-X13](Screenshots/M3-X13.png) | Passenger prices above their own room-type average | Double 1005 at RM 6,888, Triple 1008 at RM 7,038, Twin 1004 at RM 6,888 | 1005 / Double / 6888; 1008 / Triple / 7038; 1004 / Twin / 6888 | Pass |
| [M3-X14](Screenshots/M3-X14.png) | Staff who handled a cancelled booking | Staff 1000, handler of cancelled booking 1003 | 1000 | Pass |
| [M3-X15](Screenshots/M3-X15.png) | Seat availability view creation | VW_DEPARTURE_SEATS creates successfully | View created. | Pass |
| [M3-X16](Screenshots/M3-X16.png) | Active seat counts and remaining seats, ordered by seats left | Departure IDs and booked/left counts: 1001 (6/18), 1005 (2/20), 1003 (3/21), 1000 (1/23) | 1001 / 6 / 18; 1005 / 2 / 20; 1003 / 3 / 21; 1000 / 1 / 23 | Pass |
| [M3-X17](Screenshots/M3-X17.png) | Unpaid bookings view creation | VW_UNPAID_BOOKINGS creates successfully | View created. | Pass |
| [M3-X18](Screenshots/M3-X18.png) | Non-cancelled bookings without confirmed payments | Bookings 1002, 1006, 1008, oldest first | 1002; 1006; 1008 | Pass |
| [M3-E01](Screenshots/M3-E01.png) | Package keyword with no matches | Zero matches for Atlantis | 0 rows | Pass |
| [M3-E02](Screenshots/M3-E02.png) | Departure at noon on 31 Mar 2027 | Both 9001 (1 Jan 00:00) and 9002 (31 Mar 12:00) | 9001; 9002 | Pass |
| [M3-E03](Screenshots/M3-E03.png) | Pending booking at noon on 30 Nov 2026 | Both 9001 (1 Nov 00:00) and 9002 (30 Nov 12:00) | 9001; 9002 | Pass |
| [M3-E04](Screenshots/M3-E04.png) | Passport expiry at noon on 31 Dec 2027 | Both 9001 (1 Jan 00:00) and 9002 (31 Dec 12:00) | 9001; 9002 | Pass |
| [M3-E05](Screenshots/M3-E05.png) | Departure with only a cancelled booking | 1002 remains visible with 0 booked and 22 left | 1002 / 0 / 22 | Pass |
| [M3-E06](Screenshots/M3-E06.png) | NULL risk in the M2-N02 NOT IN subquery | BOOKING_PASSENGER.CUSTOMER_ID is mandatory | N | Pass |
| [M3-E07](Screenshots/M3-E07.png) | Missing passport expiry in a date search | Only the dated record 9002 matches the 2027 range. | 9002 | Pass |
