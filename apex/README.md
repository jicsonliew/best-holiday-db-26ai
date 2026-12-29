# Best Holiday in Oracle APEX SQL Workshop

These scripts use the same coursework DDL and data as the main handoffs. They were tested on Oracle AI Database 26ai Free 23.26.3.0.0 through SQL*Plus. The hosted APEX workspace has its own database and schema. Use SQL Workshop → SQL Scripts for the complete files. Use SQL Commands for individual SELECT statements.

## Existing workspace

Start with [verify.sql](verify.sql). This is read-only. Expect 20 tables, 115 columns in total, 20 primary keys, 22 foreign keys and 15 unique constraints. The clean dataset contains 113 rows and the final dataset contains 112. If any Best Holiday table already exists, use the existing data for demonstrations or obtain a separate empty schema for a new build.

## Fresh schema only

Select an empty schema with permission to create tables, identities and views. Upload and run these files in order. Review each result before proceeding. A failed DDL statement can leave earlier objects committed.

1. [01_create.sql](01_create.sql) creates the tables. It checks for existing project tables before creating anything.
2. [03_seed.sql](03_seed.sql) commits the 113 inserts in a single block. Literal ampersands use CHR(38).
3. [03b_identity.sql](03b_identity.sql) advances 17 identity generators above the imported keys.
4. Run [verify.sql](verify.sql). Check for 113 rows. Run [05_joins.sql](05_joins.sql) and [06_search.sql](06_search.sql) at this point to match the cross-test baselines.
5. [04_changes.sql](04_changes.sql) is a one-time demonstration on a disposable copy. It commits the updates and audit changes. D-02 catches the expected foreign-key error. D-03 deletes 15 rows inside a block and D-04 rolls back those deletions. Run the verification again for 112 rows. Reports now reflect the updated data.

For the DROP demonstration use the guarded SQL*Plus script in the dedicated local test schema. The web app uses the separate local BEST_HOLIDAY account and its own migrations. SQL Workshop runs the coursework database scripts only.

Regenerate these files with `python3 apex/build.py` after changing the handoffs.
