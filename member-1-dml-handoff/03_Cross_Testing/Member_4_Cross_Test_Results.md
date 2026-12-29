# Member 1 testing Member 4

Oracle AI Database 26ai Free Release 23.26.3.0.0 - Develop, Learn, and Run for Free · BH26_GROUP_TEST / FREEPDB1 · 5/5 passed.

The checks use the clean 113-row seed. The [SQL*Plus results](Oracle_Results.txt) include all returned columns. The [CSV](Member_4_Cross_Test_Results.csv) includes the SQL for each case. Screenshots render the captured SQL and output.

| Test | Action | Expected | Actual | Result |
|---|---|---|---|---|
| [M1-X01](Screenshots/M1-X01.png) | Department names are mandatory. | ORA-01400, follow-up query returns 0 | ORA-01400: cannot insert NULL into ("BH26_GROUP_TEST"."DEPARTMENT"."DEPARTMENT_NAME"); 0 | Pass |
| [M1-X02](Screenshots/M1-X02.png) | Department names must be unique. | ORA-00001, follow-up query returns 0 | ORA-00001: unique constraint (BH26_GROUP_TEST.UQ_DEPARTMENT_NAME) violated on table BH26_GROUP_TEST.DEPARTMENT columns (DEPARTMENT_NAME); ORA-03301: (ORA-00001 details) row with column values (DEPARTMENT_NAME:'Account') already exists; 0 | Pass |
| [M1-X03](Screenshots/M1-X03.png) | An employee needs a valid department. | ORA-02291, follow-up query returns 0 | ORA-02291: integrity constraint (BH26_GROUP_TEST.FK_STAFF_DEPARTMENT) violated - parent key not found; 0 | Pass |
| [M1-X04](Screenshots/M1-X04.png) | A negative package price is invalid. | ORA-02290, follow-up query returns 2388 | ORA-02290: check constraint (BH26_GROUP_TEST.CK_DEPARTURE_PRICE) violated; 2388 | Pass |
| [M1-X05](Screenshots/M1-X05.png) | An automatic key must be outside the seed range. | Generated ID 1004, zero test rows after rollback | 1004; 0 | Pass |
