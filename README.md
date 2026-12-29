# Best Holiday Sdn Bhd · WIA2001 · Oracle Database 26ai Free

This repository combines the four coursework handoffs from upstream commit `1b16b55` with the staff web app. The group scripts ran on **Oracle AI Database 26ai Free 23.26.3.0.0**, service `FREEPDB1`. SQL*Plus ran the SQL and PL/SQL. Podman hosted the database on Apple Silicon.

## Group submission

The original coursework run and evidence use SQL*Plus. For the group video, follow the SQL Developer guide below. The [verification transcript](tests/coursework/oracle-results.txt) records the database output. The 152 PNGs render the captured SQL*Plus results with labels for the report.

[Development evidence and report section guide](coursework/README.md) · [Full SQL appendix](coursework/Appendix-B.sql) · [Original SQL*Plus demo](coursework/Demo.sql)

The four assignment roles were covered centrally. The 60 cross-tests passed in a disposable schema on Oracle 26ai Free. The original date failures and corrected results are recorded in [Date retests](coursework/Date-retests.md).

[APEX SQL Workshop scripts and instructions](apex/README.md) are available for a separate schema. The staff app uses its own schema.

## SQL Developer video and expanded dataset

[Setup and recording guide](coursework/sql-developer/README.md) · [Four video statements](coursework/sql-developer/Video.sql) · [Table counts and results](coursework/sql-developer/Dataset-summary.md) · [48 read-only queries](coursework/sql-developer/SQL-Developer-Worksheet.sql)

The optional demo adds 356 fictional rows to the 112-row post-DML copy. It brings the total to **468 rows, 39 bookings and 73 passenger records**. The 60 cross-tests use the original 113-row seed. Use the separate video schema to rehearse without changing the coursework copy.

| Member | Deliverables | Cross-tests on the original seed |
|---|---|---|
| 1 · Phong Xiao Wei | [113 inserts, updates, deletes and rollback](member-1-dml-handoff/01_Scripts/) | [Member 4 DDL · 5/5](member-1-dml-handoff/03_Cross_Testing/Member_4_Cross_Test_Results.md) |
| 2 · Joyce Wong Tze Eng | [Searches, nested queries and two views](member-2-query-handoff/01_Scripts/) | [Member 3 joins and aggregates · 13/13](member-2-query-handoff/03_Cross_Testing/Member_3_Cross_Test_Results.md) |
| 3 · Daniel Goh Zhi Qian | [Six joins and five aggregate reports](member-3-query-handoff/01_Scripts/) | [Member 2 queries and boundary cases · 25/25](member-3-query-handoff/03_Cross_Testing/Member_2_Cross_Test_Results.md) |
| 4 · Jicson Liew | [20 tables, three ALTER examples and guarded DROP](member-4-ddl-handoff/01_Scripts/) | [Member 1 updates and deletes · 17/17](member-4-ddl-handoff/03_Cross_Testing/Member_1_Cross_Test_Results.md) |

Each member folder includes SQL, screenshots and a cross-test report with a CSV and SQL*Plus results. The [complete verification transcript](tests/coursework/oracle-results.txt) includes the Oracle version, all 20 DESCRIBE outputs, query results, expected constraint errors, and the final integrated run. The PNGs are renders of the captured SQL*Plus text, with SQL labels added for readability. The first five DDL cross-tests were added for this edition because the upstream repository had no Member 1 cross-test report.

### Run the group work

Use the [Oracle startup instructions](#start-oracle-26ai-free-on-apple-silicon) below. In a disposable local PDB, create a fresh test account using SQL*Plus as SYSDBA. Type a new password at the hidden prompt. Use letters and digits, beginning with a letter.

```sql
ALTER SESSION SET CONTAINER=FREEPDB1;
SET VERIFY OFF
ACCEPT test_password CHAR PROMPT 'New test account password: ' HIDE
CREATE USER BH26_GROUP_TEST IDENTIFIED BY "&test_password" QUOTA 100M ON USERS;
UNDEFINE test_password
GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE VIEW TO BH26_GROUP_TEST;
```

Run **one** of the following options from the repository root. Each requires a fresh, empty test account. The scripts create, alter, drop and rebuild the tables. The guard checks the owner, current schema and PDB.

- **Demonstration** with SQL*Plus installed on your host

  ```sh
  sqlplus -L BH26_GROUP_TEST@//127.0.0.1:1521/FREEPDB1 @run_group.sql
  ```

- **Full verification** with Python 3.10+ and SQL*Plus on the host

  ```sh
  python3 tests/coursework/run.py
  ```

- **Full verification** using SQL*Plus inside the Oracle container

  ```sh
  BH_SQLPLUS='podman exec -i best-holiday-oracle sqlplus -s -L' python3 tests/coursework/run.py
  ```

The full runner checks the integrated sequence, then rebuilds for independent cross-tests. It checks the original seed before the updates, then runs the six scripts together again. The counts are **113 before DML and 112 after DML**. U-06 inserts one audit entry and D-01 removes two. D-02 must reject the referenced customer with ORA-02292. D-03 temporarily deletes 15 child and parent rows. D-04 restores all 15. The 17 identity columns seeded with explicit IDs are advanced above the imported keys.

For a fresh set of evidence images, install Google Chrome and run `npm ci --prefix app` followed by `node tests/coursework/screens.cjs`. The [20 DESCRIBE images](member-4-ddl-handoff/02_Screenshots/M4/) show names, types and nullability. The [DDL](member-4-ddl-handoff/01_Scripts/01_ddl_create.sql) defines keys and checks. The [test runner](tests/coursework/run.py) verifies 115 columns, 20 primary keys, 15 unique constraints, 22 foreign keys and zero disabled or unvalidated constraints.

## Staff application

Use the separate **BEST_HOLIDAY** owner and **70-row** app fixtures below. The staff migrations add packages, triggers and views. The group submission uses its own dataset and scripts. Keep these installations in separate schemas.

A WIA2001 database coursework project for a travel agency. The Node.js and Express staff app uses Oracle Database 26ai Free through node-oracledb Thin mode. It covers customers, departures, bookings, payments, invoices, instalments, insurance, cancellations and refunds. The database has 20 tables and 22 foreign keys. All included customer, staff and booking fixtures are fictional.

## Files and run order

| Step | Script | Account |
| --- | --- | --- |
| 1 | `sql/00_create_schema.sql` creates the local owner in `FREEPDB1`. Run once. | `SYS AS SYSDBA` |
| 2 | `sql/01_build.sql` runs V001 table creation, V002 relationship constraints via `ALTER TABLE`, and V003 invoice and audit triggers. Run against the empty coursework schema. | `BEST_HOLIDAY` |
| 3 | `sql/02_seed.sql` inserts one transaction of fictional fixtures. Run once per clean build. | `BEST_HOLIDAY` |
| 4 | `sql/03_verify.sql` runs `verify_schema_contract.sql` and the rolled-back probes in `verify_seed_smoke.sql`. | `BEST_HOLIDAY` |
| 5 | `sql/04_grant_phase2.sql` grants the owner permission to compile the package and views. | `SYS AS SYSDBA` |
| 6 | `sql/05_install_phase2.sql` deploys V004 `BH_OPERATIONS` and V005's five report views. | `BEST_HOLIDAY` |
| 7 | `sql/06_verify_phase2.sql` runs the booking, finance, report and threshold tests. | `BEST_HOLIDAY` |
| 8 | `sql/10_install_phase3.sql` installs the staff app views and maintenance package (V006 and V007). | `BEST_HOLIDAY` |
| 9 | `sql/11_create_staff_runtime.sql` creates the local runtime account and applies its grants. Run once after step 8. Use `sql/12_refresh_staff_runtime_grants.sql` after a rebuild with an existing runtime account. | `SYS AS SYSDBA` to create, `BEST_HOLIDAY` to refresh |
| Upgrade | `sql/13_upgrade_staff_workflows.sql` applies V007 to an existing Phase 3 installation and refreshes its grants. | `BEST_HOLIDAY` |
| Optional | `sql/90_reset.sql` permanently drops the coursework packages, views and tables. | `BEST_HOLIDAY` |

Build, seed and verification share `sql/require_owner.sql`. Always run scripts from the top-level entry points so the connection guards and SQL*Plus error handling apply.

## Start Oracle 26ai Free on Apple Silicon

Install Podman on macOS and allow room for the VM, container image and database files. The live run used Podman 6.2.1 on Apple Silicon and the native ARM64 Slim build of Oracle AI Database 26ai Free. See the [official Podman installer](https://podman.io/docs/installation) and the [Oracle Free Slim image documentation](https://github.com/gvenzl/oci-oracle-free).

In Terminal, change into the extracted project directory, which contains this README and `sql/`. Create a dedicated VM once. If it already exists, start it with the second command. Use regular macOS Terminal for this step if Apple's virtualization service rejects a launch from an automation session.

```sh
podman machine init --provider applehv --cpus 2 --memory 4096 --disk-size 25 best-holiday
podman machine start best-holiday
podman info
```

Create the admin password secret once for the dedicated VM. Enter a strong password at the hidden prompt. The command keeps the password out of shell history and removes it from the shell variable when finished.

```sh
bash -c 'set -o pipefail
read -rs -p "Oracle admin password: " bh_admin_password || exit 1
printf "\n"
printf "%s" "$bh_admin_password" | podman secret create oracle_pwd -'
```

Pull the pinned image and start the container. The host port is only exposed on loopback. Keep the named volume across restarts.

```sh
podman pull ghcr.io/gvenzl/oracle-free:23.26.3-slim
podman run -d --name best-holiday-oracle \
  -p 127.0.0.1:1521:1521 \
  --secret=oracle_pwd \
  --env ORACLE_PASSWORD_FILE=/run/secrets/oracle_pwd \
  --health-cmd healthcheck.sh --health-interval 10s --health-retries 30 --health-start-period 5m \
  -v best-holiday-data:/opt/oracle/oradata \
  ghcr.io/gvenzl/oracle-free:23.26.3-slim
podman logs --tail 100 best-holiday-oracle
```

Wait for `DATABASE IS READY TO USE!` in the logs. The image includes SQL*Plus. On a later day, use `podman machine start best-holiday` followed by `podman start best-holiday-oracle`. The listener is available at `127.0.0.1:1521/FREEPDB1` while the container runs.

## Create the schema and run verification

Copy the SQL files into the container. Run this again after editing any SQL files. Staging on the container filesystem avoids the shared-folder read errors observed on the Mac.

```sh
COPYFILE_DISABLE=1 tar --format=ustar -C sql -cf - . |
  podman exec -i best-holiday-oracle sh -ec 'mkdir -p /tmp/best-holiday-workspace-sql; tar -xf - -C /tmp/best-holiday-workspace-sql'
```

The first command asks you to create the separate `BEST_HOLIDAY` password in a hidden SQL*Plus prompt. For this prompt choose a fresh password of 16–30 characters using uppercase and lowercase letters, digits and underscores, beginning with a letter. The three owner commands then prompt for that password. Run them in order and resolve any error before proceeding to the next command.

```sh
podman exec -it best-holiday-oracle sqlplus -L '/ as sysdba' @/tmp/best-holiday-workspace-sql/00_create_schema.sql
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/01_build.sql
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/02_seed.sql
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/03_verify.sql
```

A successful run prints `PASS S01` through `PASS S12` and the line `BEST_HOLIDAY Phase 1 Oracle verification passed.` Check the output for unexpected `SP2-` messages. SQL*Plus handles its own command errors separately from Oracle SQL errors. The smoke script rolls back all probe changes.

An existing disposable Oracle Free server can run the same SQL*Plus entry points without Podman. Connect as `SYS AS SYSDBA` to the root container and run `@sql/00_create_schema.sql`. Connect as `BEST_HOLIDAY` to the `FREEPDB1` service and run `@sql/01_build.sql`, `@sql/02_seed.sql`, and `@sql/03_verify.sql` in separate SQL*Plus sessions from the project directory.

## Install and run Phase 2

Use the existing Phase 1 schema and seed. Stage the updated SQL using the copy command above. Run these commands in order.

```sh
podman exec -it best-holiday-oracle sqlplus -L '/ as sysdba' @/tmp/best-holiday-workspace-sql/04_grant_phase2.sql
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/05_install_phase2.sql
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/03_verify.sql
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/06_verify_phase2.sql
```

`BH_OPERATIONS.CREATE_BOOKING` accepts passengers and their room IDs as paired arrays. With an initial deposit and its receipt, the procedure creates the booking, its passengers and the confirmed payment in one call. With the deposit omitted, the booking is pending and holds seats. Subsequent calls can post or resolve payments, approve a plan, issue an invoice, link and verify insurance, and assess cancellations or record refunds.

The caller owns the transaction. Commit the complete successful business operation. Roll back the caller's transaction if a sequence of calls fails. A failed API call rolls back that call's changes and audit rows to its own savepoint. Use the two-phase fixtures for testing, since those scripts expect the original seed and roll back their writes.

Run the reports, the audited fictional DML example, the competing-session test and the four-statement demo from the project directory.

```sh
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/07_phase2_reports.sql
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/08_dml_examples.sql
python3 tests/run_concurrency.py
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/09_phase2_demo.sql
```

The concurrency runner prompts once for the schema password. Run it when the seed is otherwise idle. It uses local container SYS authentication to observe Oracle's blocking session and rolls back both fixture transactions. Run `verify_phase2_seed_fingerprint.sql` as local SYSDBA before and after the suite to compare the seed fingerprints.

## Run the Phase 3 staff app

The app uses Node.js 24 LTS or another version declared in `app/package.json`. It connects to `127.0.0.1:1521/FREEPDB1` over node-oracledb Thin mode. After installing Phase 2, apply the staff migrations and create the restricted runtime account.

```sh
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/10_install_phase3.sql
podman exec -it best-holiday-oracle sqlplus -L '/ as sysdba' @/tmp/best-holiday-workspace-sql/11_create_staff_runtime.sql
```

Use a fresh runtime password of 16–30 characters made from letters, digits and underscores, beginning with a letter. The runtime connects as `BH_STAFF_APP`. The owner, `BEST_HOLIDAY`, runs migrations and demo setup. SYSDBA creates the accounts. On an existing Phase 3 schema, use `sql/13_upgrade_staff_workflows.sql` as the owner.

Set up the local application configuration.

```sh
cd app
npm ci
cp .env.example .env
chmod 600 .env
```

Set `ORACLE_PASSWORD` in `.env` to the runtime password and `SESSION_SECRET` to an independent random value of at least 32 bytes. Set `PORT` to an available port if `3080` is taken. Use a private file outside this repository containing the schema owner's password to provision the four fictional staff accounts. Reruns reuse the local demo passwords. The setup writes salted hashes to Oracle and stores the generated passwords in the owner-only `.demo-staff.json`.

```sh
npm run demo:staff -- --owner-password-file /path/to/private-owner-password
npm start
```

Open [the local sign-in page](http://127.0.0.1:3080/login) using the port you configured. Retrieve the generated password for your demo role from `app/.demo-staff.json` locally.

| Username | Role | Main screens |
| --- | --- | --- |
| `demo_sales` | Sales | Customer history and updates, departures, bookings, deposits and invoice issuance |
| `demo_accounts` | Accounts | Later payments, pending receipts, invoices, cancellations and refunds |
| `demo_ops` | Operations | Group and flight maintenance, passenger insurance, family coverage and document readiness |
| `demo_manager` | Management | Instalment approval, departure scheduling and pricing, staff directory and audit history |

The app resolves the staff ID and role from Oracle for each signed-in request. It uses bind variables and calls `BH_OPERATIONS` for booking, payment, instalment approval, invoice, policy verification, cancellation and refund. `BH_STAFF_MAINTENANCE` adds the operations required by the staff screens. The runtime can execute the two packages and read the application views. Staff sign in again after a local server restart.

The manager’s instalment screen lists eligible bookings and approved plans. The approved schema records terms at approval, so staff confirm a customer's request with the customer before approving it. Deposit minimums, seat-hold expiration and refund policy decisions remain visible on the booking desk and reports.

## Staff app tests

Run browser tests against a disposable, seeded Oracle installation and a running app with demo staff provisioned. The browser suites commit fictional fixtures. Run `sql/verify_phase3_fixture.sql` as the owner to create a fresh two-seat departure for each verification run. It prints the departure ID. The browser suite expects Google Chrome on macOS or an installed Playwright Chromium on other platforms. Set `BH_CHROME` to an alternate browser executable if needed.

For the booking, finance and maintenance suites, replace the example arguments with the IDs printed by the preceding commands. Set `BH_APP_URL` if you are using a different port.

```sh
cd app
BH_TEST_DEPARTURE=1026 npm run test:browser
BH_TEST_DEPARTURE=1026 BH_TEST_BOOKING=1050 npm run test:finance
BH_TEST_DEPARTURE=1026 BH_TEST_BOOKING=1050 npm run test:maintenance
```

Run `sql/verify_phase3_browser_booking.sql` with the booking and departure IDs after the booking suite and before the finance suite. Run the matching `verify_phase3_browser_finance.sql` and `verify_phase3_maintenance.sql` scripts for the later suites. Their headers describe the expected arguments. Run `sql/verify_phase3_permissions.sql` as `BH_STAFF_APP` to test runtime grants.

For the role handoff test, create two more fictional departures with `sql/verify_phase3_fixture.sql`. Use one for the shared booking and the other for cancellation and refund. Substitute your new departure IDs.

```sh
BH_HANDOFF_TRIP=1043 BH_REFUND_TRIP=1044 npm run test:acceptance
```

Run `sql/verify_phase31_acceptance.sql` as the owner with the handoff booking ID, handoff departure ID, refund booking ID and refund departure ID printed by the test.

## Reset the disposable schema

The reset script requires the matching coursework table marker and explicit confirmation. It drops the workflow package and Phase 2 and 3 views, then drops the coursework tables in child-first order with `PURGE`. Oracle commits DDL, so an interrupted reset can leave some objects dropped. The owner and runtime accounts stay available for a rebuild.

```sh
podman exec -it best-holiday-oracle sqlplus -L best_holiday@//localhost:1521/FREEPDB1 @/tmp/best-holiday-workspace-sql/90_reset.sql
```

Type `202001` to proceed. Press Enter to cancel. After reset, rerun the Phase 1 build and seed, install Phases 2 and 3, then use `12_refresh_staff_runtime_grants.sql` for an existing runtime account and rerun staff setup. A failed build can leave applied DDL. Review the error and use the guarded reset before retrying.

## Verification status

The [app database regression](tests/coursework/app-regression.txt) passed S01–S12 and P01–P19 and installed the Phase 3 views and packages. The tests used a separate disposable owner with the schema name substituted for isolation. The original owner and working data were preserved.

The [browser and Oracle verification](tests/coursework/browser-regression.txt) passed B01–B21 and A01–A07, including the runtime privilege checks and the database checks for the committed records. The run used a temporary owner and runtime account, with their names substituted in the test copy of the app. All temporary accounts were removed after verification.

The deposit minimum, seat-hold expiry, refund policy and a persistent instalment request queue still require group decisions. The current app demonstrates the existing rules and manager approvals.
