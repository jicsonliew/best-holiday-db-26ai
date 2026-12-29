-- WIA2001 | SQL*Plus | Oracle AI Database 26ai Free
-- Clean disposable owner only. Run from the repository root.
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET DEFINE OFF
SET AUTOCOMMIT OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET SQLBLANKLINES ON
SET PAGESIZE 200
SET LINESIZE 240
SET MARKUP CSV ON QUOTE ON
ALTER SESSION SET nls_date_format = 'YYYY-MM-DD HH24:MI:SS';
ALTER SESSION SET nls_numeric_characters = '.,';
DECLARE
    objects_found NUMBER;
BEGIN
    SELECT COUNT(*) INTO objects_found FROM user_objects;
    IF USER <> 'BH26_GROUP_TEST'
       OR SYS_CONTEXT('USERENV','CURRENT_SCHEMA') <> USER
       OR SYS_CONTEXT('USERENV','CON_NAME') <> 'FREEPDB1'
       OR objects_found <> 0 THEN
        RAISE_APPLICATION_ERROR(-20001,'Use a fresh BH26_GROUP_TEST schema in FREEPDB1');
    END IF;
END;
/
SELECT banner_full FROM v$version;
PROMPT 01 - Build the twenty tables
@@member-4-ddl-handoff/01_Scripts/01_ddl_create.sql
PROMPT 02 - Run ALTER and DROP examples, then rebuild
@@member-4-ddl-handoff/01_Scripts/02_ddl_alter_drop.sql
@@member-4-ddl-handoff/01_Scripts/01_ddl_create.sql
PROMPT 03 - Load the fictional seed
@@member-1-dml-handoff/01_Scripts/03_dml_insert.sql
PROMPT 04 - Apply the changes and demonstrate rollback
@@member-1-dml-handoff/01_Scripts/04_dml_update_delete.sql
PROMPT 05 - Joins and aggregates
@@member-3-query-handoff/01_Scripts/05_queries_join_aggregate.sql
PROMPT 06 - Searches, nested queries and views
@@member-2-query-handoff/01_Scripts/06_queries_nested_search.sql
PROMPT Group scripts complete
EXIT SUCCESS ROLLBACK
