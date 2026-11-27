/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: run_core_schema.sql
Scope: Rebuild the ten-table core schema from sample data.
Run this file with @ from SQL Developer Run Script (F5).
Use a test schema. Each run deletes data in the ten core tables and the retired attendance table if present.
*/

SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SELECT USER AS connected_as, SYSDATE AS run_on FROM dual;

-- 0. Remove existing tables in child-first order, then reset the sequence.
PROMPT Rebuilding the 10 core LuxeStay tables. Existing core and retired attendance data will be deleted.

DECLARE
    v_reset_tables CONSTANT SYS.ODCIVARCHAR2LIST := SYS.ODCIVARCHAR2LIST(
        'HMS_AUDIT_LOGS',
        'HMS_HOUSEKEEPING_ATTENDANCE', -- Retired table from earlier builds.
        'HMS_STAFF',
        'HMS_PAYMENTS',
        'HMS_HOTEL_CHARGES',
        'HMS_SEASONAL_PRICING',
        'HMS_ROOM_ALLOCATIONS',
        'HMS_RESERVATIONS',
        'HMS_GUESTS',
        'HMS_ROOMS',
        'HMS_ROOM_TYPES'
    );
    e_missing_table EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_missing_table, -942);
    e_missing_sequence EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_missing_sequence, -2289);
BEGIN
    IF SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') <> USER THEN
        RAISE_APPLICATION_ERROR(-20200, 'Connect as the owner of the core test schema.');
    END IF;

    -- Stop before any drops if an out-of-scope table depends on these keys.
    FOR dependency IN (
        SELECT fk.owner, fk.table_name, parent_key.table_name AS parent_table
        FROM all_constraints fk
        JOIN user_constraints parent_key
          ON parent_key.constraint_name = fk.r_constraint_name
        WHERE fk.constraint_type = 'R'
          AND fk.r_owner = USER
          AND parent_key.table_name IN (SELECT column_value FROM TABLE(v_reset_tables))
          AND (
              fk.owner <> USER
              OR fk.table_name NOT IN (SELECT column_value FROM TABLE(v_reset_tables))
          )
    ) LOOP
        RAISE_APPLICATION_ERROR(-20201,
            'Cannot rebuild the core schema: ' || dependency.owner || '.' ||
            dependency.table_name || ' references ' || dependency.parent_table || '.');
    END LOOP;

    FOR i IN 1 .. v_reset_tables.COUNT LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP TABLE ' || v_reset_tables(i);
        EXCEPTION
            WHEN e_missing_table THEN
                NULL;
        END;
    END LOOP;

    BEGIN
        EXECUTE IMMEDIATE 'DROP SEQUENCE hms_payment_ref_seq';
    EXCEPTION
        WHEN e_missing_sequence THEN
            NULL;
    END;
END;
/

-- 1. Tables in dependency order
@@00_room_types.sql
@@01_rooms.sql
@@02_guests.sql
@@03_reservations.sql
@@04_room_allocations.sql
@@05_hotel_charges.sql
@@06_seasonal_pricing.sql
@@07_payments.sql
@@08_staff.sql
@@10_audit_logs.sql

-- 2. Sequence, indexes, and sample data
@@11_sequences.sql
@@12_indexes.sql
@@12a_sample_data.sql
@@12b_hotel_charges_data.sql

-- 3. PL/SQL and triggers
@@13_functions.sql
@@14_procedures.sql
@@15_package.sql
@@16_triggers.sql

-- Expected: no compilation errors and ROOM_101_STAYS = 2.
SELECT name, type, line, position, text
FROM user_errors
WHERE attribute = 'ERROR'
  AND (name LIKE 'HMS\_%' ESCAPE '\' OR name LIKE 'TRG\_HMS\_%' ESCAPE '\')
ORDER BY name, type, sequence;

SELECT hms_operations.room_stay_count(room_id) AS room_101_stays
FROM hms_rooms
WHERE room_number = '101';

WHENEVER SQLERROR CONTINUE NONE
