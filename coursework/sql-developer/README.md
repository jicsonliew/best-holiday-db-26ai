# Best Holiday | SQL Developer recording guide

Connect to Oracle AI Database 26ai Free using **Basic**, host `127.0.0.1`, port `1521`, service name `FREEPDB1` and role **Default**. Use the dedicated **BH26_VIDEO** account for recording. Keep the original coursework and staff app accounts separate.

## Prepare once, off camera

1. On a disposable local database, ask the database administrator to create an empty `BH26_VIDEO` user in `FREEPDB1` with a 100 MB quota on `USERS` and privileges `CREATE SESSION`, `CREATE TABLE`, `CREATE SEQUENCE` and `CREATE VIEW`. Set the password privately in SQL Developer.
2. Download or clone the whole repository. Open [Prepare-video.sql](Prepare-video.sql) from disk so its relative paths can find the member scripts. Select the **BH26_VIDEO** connection and press **F5** (Run Script). It creates 20 tables, loads the 113-row seed, applies the DML, creates the views, adds 356 rows and prepares the starting price for the recording.
3. Check [Show-tables.sql](Show-tables.sql) with **F5**. Expect 20 tables and 468 rows. In the Connections tree, refresh **Tables**. Check that **BOOKING → Columns** has no REMARKS and that **DEPARTURE → Data** shows 2,388 for departure 1004.

## Record exactly four statements

Open [Video.sql](Video.sql). Highlight only the current statement and press **F9** (Run Statement, **Fn+F9** on some Macs). Use the same connection and worksheet for all four. Refresh the table tabs to show changes.

| Presenter | Statement | Expected result |
|---|---|---|
| Jicson | Add REMARKS to BOOKING | Show the table list first. Refresh Columns and point to the new VARCHAR2(200) column. |
| Xiao Wei | Update departure 1004 | One row updated. The price changes from MYR 2,388 to MYR 2,588. |
| Daniel | Join packages, departures, bookings and payments | 10 packages. Hokkaido Summer 8D leads with 11 confirmed payments totalling MYR 42,603.34 before refunds. |
| Joyce | Compare each price to the average | Four departures exceed MYR 4,143.45. In order, Japan Sakura, Hokkaido, Melbourne and Korea. |

Between takes, close any pending edits and run [Reset-video.sql](Reset-video.sql) with **F5** in **BH26_VIDEO**. It removes REMARKS and restores the original price. Oracle DDL commits changes, so running rollback alone cannot undo the added column. The reset checks the account, PDB and booking count before changing anything.

## Explore the data

- [Dataset summary](Dataset-summary.md) gives all 20 table counts and the expected results after the price update.
- [Explore-new-data.sql](Explore-new-data.sql) covers seats, instalment balances, refunds and unpaid bookings. [Video-Practice.sql](Video-Practice.sql) contains read-only checks and the two video queries.
- [SQL-Developer-Worksheet.sql](SQL-Developer-Worksheet.sql) contains 48 read-only statements for exploring the tables and reports.
- [Add-demo-data.sql](Add-demo-data.sql) is included in preparation. Run it separately only on a verified 112-row copy after scripts 01, 03 and 04, with no pending changes. It checks the schema and baseline, rejects duplicates and verifies the new records before committing. The original cross-tests use the unexpanded seed.

The preparation, four statements, reset and read-only worksheets were tested on a disposable Oracle 26ai Free schema using SQL*Plus. Two consecutive takes passed. The instructions above describe the SQL Developer controls.
