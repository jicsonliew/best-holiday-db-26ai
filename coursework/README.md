# Best Holiday · Group 4 development evidence

The member numbers below identify the assignment sections. The group development and verification were run centrally. The test records describe the work performed and do not attest to individual participation.

## What to use in the report

| Section | Evidence |
|---|---|
| 7.2, 8.1 · Member 4 | [DDL](../member-4-ddl-handoff/01_Scripts/) · [DESCRIBE and ALTER evidence](../member-4-ddl-handoff/02_Screenshots/M4/) |
| 8.2, 9 · Member 1 | [Seed and DML](../member-1-dml-handoff/01_Scripts/) · [20 table snapshots and 17 before/after cases](../member-1-dml-handoff/02_Screenshots/M1/) |
| 8.3 · Member 2 | [7 searches, 7 nested queries and 2 views with their queries](../member-2-query-handoff/01_Scripts/) · [18 results](../member-2-query-handoff/02_Screenshots/M2/) |
| 8.4 · Member 3 | [6 joins and 5 aggregates](../member-3-query-handoff/01_Scripts/) · [11 results](../member-3-query-handoff/02_Screenshots/M3/) |
| 10.1 · DDL checks | [5 cases](../member-1-dml-handoff/03_Cross_Testing/Member_4_Cross_Test_Results.md) |
| 10.2 · DML checks | [17 cases](../member-4-ddl-handoff/03_Cross_Testing/Member_1_Cross_Test_Results.md) |
| 10.3 · Reports | [13 cases](../member-2-query-handoff/03_Cross_Testing/Member_3_Cross_Test_Results.md) |
| 10.4 · Searches | [25 cases](../member-3-query-handoff/03_Cross_Testing/Member_2_Cross_Test_Results.md) |
| Appendix B | [Complete SQL](Appendix-B.sql) for a fresh disposable BH26_GROUP_TEST owner in FREEPDB1. This includes destructive DDL. |

The [query notes](Query-results.md) pair each query with its business purpose, SQL and result. The [receipt reconciliation](Receipt-check.md) independently adds each confirmed payment once. Every cross-test folder contains the exact SQL, expected and actual results, verdicts and evidence links in its CSV. PNGs are rendered SQL*Plus transcripts. The images use the SQL*Plus results, with labels added for readability. For live demonstrations, use the matching dataset described below.

## Development findings for section 11

**DDL.** The normalized ERD and the Oracle catalog match on all 20 table names and 115 column names. The booking passenger key uses both booking and customer IDs, so a policy can reference the exact traveller on that trip. The 22 foreign keys include this composite relationship as one constraint. Oracle rejected missing mandatory data, duplicate department names, orphan staff records and a negative departure price.

**DML.** Explicit seed IDs would conflict with later generated identifiers. The seed advances 17 identity generators above their imported keys and the generated department test returned 1004. D-02 produced ORA-02292 and retained customer 1001. Deleting dependents first let the test remove 15 rows temporarily and rollback restored all of them.

**Searches.** A date-only upper bound at midnight omitted noon on the last day. Applying TRUNC to the date values restored the missing records. The three retests returned both 9001 and 9002, and the separate NULL expiry case returned only 9002. The original failed results are retained in [Date-retests](Date-retests.md).

**Reports.** Joining payment and passenger details directly could repeat a receipt for every traveller. The sales report joins packages, departures, bookings and payments, so each confirmed receipt contributes once. The 10 confirmed payments sum to MYR 15,064. An inline NULL fixture also confirmed that COUNT of an amount excludes missing values and SUM ignores them.

**Integration.** The initial SQL*Plus run encountered ORA-03405 when a table label followed the terminating semicolon. Moving the label above the statement resolved the error. The full run committed 113 rows, added one audit record, removed two audit rows and restored the temporary deletions. This 112-row result is the starting point for the optional [468-row video dataset](sql-developer/README.md).

## Original SQL*Plus demonstration on the 113-row seed

Use [Demo.sql](Demo.sql) one statement at a time in SQL*Plus. For the group recording with ALTER TABLE and the expanded dataset, use the [SQL Developer guide](sql-developer/README.md). For the table walkthrough, run DESCRIBE BOOKING, DESCRIBE BOOKING_PASSENGER and DESCRIBE INSURANCE. Use only the two read-only queries in that account.

1. **M4-C10** — Show the CREATE TABLE text and the existing BOOKING columns and constraints. The table already exists.
2. **U-02** — Show the update in SQL*Plus. To demonstrate it live, use a separate disposable schema with only scripts 01 and 03 loaded, then show the change from MYR 2,388 to MYR 2,588. The coursework copy already has the latter price.
3. **M3-A02** — Select and run the report. The highest gross receipts are MYR 5,688 for China.
4. **M2-N05** — Run the nested query. The final mean is MYR 4,004.67. Japan at MYR 6,888 and South Korea at MYR 4,288 are above it.

The original seed average was MYR 3,971.33. Use that figure for the clean-seed cross-test and MYR 4,004.67 for this original SQL*Plus demo. Keep the staff app and its separate 70-row schema out of the coursework demonstration.
