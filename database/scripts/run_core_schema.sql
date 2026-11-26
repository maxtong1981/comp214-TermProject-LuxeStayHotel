/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: run_core_schema.sql
Scope: First run of the ten-table core schema.
Run this file with @ from SQL Developer Run Script (F5).
Use a test schema without LuxeStay objects.
*/

SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SELECT USER AS connected_as, SYSDATE AS run_on FROM dual;

-- 1. Tables in dependency order
@@00_room_types.sql
@@01_rooms.sql
@@02_guests.sql
@@03_reservations.sql
@@04_room_allocations.sql
@@06_seasonal_pricing.sql
@@07_payments.sql
@@08_staff.sql
@@09_housekeeping_attendance.sql
@@10_audit_logs.sql

-- 2. Sequence, indexes, and sample data
@@11_sequences.sql
@@12_indexes.sql
@@12a_sample_data.sql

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
