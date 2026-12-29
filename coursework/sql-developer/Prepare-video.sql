-- Run once with F5 from this file in a fresh BH26_VIDEO schema.
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET SERVEROUTPUT ON
SET DEFINE OFF
SET SQLBLANKLINES ON
DECLARE
    object_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO object_count FROM user_objects;
    IF USER <> 'BH26_VIDEO' OR SYS_CONTEXT('USERENV','CURRENT_SCHEMA') <> USER
       OR SYS_CONTEXT('USERENV','CON_NAME') <> 'FREEPDB1' OR object_count <> 0 THEN
        RAISE_APPLICATION_ERROR(-20041, 'Use a fresh BH26_VIDEO schema in FREEPDB1');
    END IF;
END;
/
@@../../member-4-ddl-handoff/01_Scripts/01_ddl_create.sql
@@../../member-1-dml-handoff/01_Scripts/03_dml_insert.sql
@@../../member-1-dml-handoff/01_Scripts/04_dml_update_delete.sql
@@../../member-2-query-handoff/01_Scripts/06_queries_nested_search.sql
@@Add-demo-data.sql
@@Reset-video.sql
