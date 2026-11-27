/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: demo_core_schema.sql
Prerequisites: Run run_core_schema.sql in the same Oracle test schema first.
Use SQL Developer Run Script (F5), with autocommit off and no pending work.
To capture evidence, run the setup through SAVEPOINT once, then run each
PROMPT section in order in the same worksheet and capture it before moving on.
Finish with section 10 or roll back if you stop early.
Expected failures print Oracle's error and continue. Unexpected errors stop a
full script run. Demo DML is rolled back. Sequence and identity values can advance.
*/

SET SERVEROUTPUT ON
SELECT USER AS connected_as, SYSDATE AS run_on FROM dual;
SET ECHO ON
SET FEEDBACK ON
SET LINESIZE 160
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SAVEPOINT hms_demo_start;

PROMPT 01A HMS_ROOM_TYPES sample rows and total
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT room_type_id, room_type_name, COUNT(*) OVER () AS total_rows
FROM hms_room_types
ORDER BY room_type_id;

PROMPT 01B HMS_ROOMS sample rows and total
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT room_id, room_number, room_type, operational_status, COUNT(*) OVER () AS total_rows
FROM hms_rooms
ORDER BY room_id;

PROMPT 01C HMS_GUESTS sample rows and total
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT guest_id, profile_names, membership_level, loyalty_points, COUNT(*) OVER () AS total_rows
FROM hms_guests
ORDER BY guest_id;

PROMPT 01D HMS_RESERVATIONS sample rows and total
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT reservation_id, guest_reference, reservation_status, total_reservation_amount, COUNT(*) OVER () AS total_rows
FROM hms_reservations
ORDER BY reservation_id;

PROMPT 01E HMS_ROOM_ALLOCATIONS sample rows and total
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT allocation_id, room_reference, reservation_reference, allocation_status, COUNT(*) OVER () AS total_rows
FROM hms_room_allocations
ORDER BY allocation_id;

PROMPT 01F HMS_HOTEL_CHARGES sample rows and total
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT charge_id, reservation_reference, charge_type, amount_due, COUNT(*) OVER () AS total_rows
FROM hms_hotel_charges
ORDER BY charge_id;

PROMPT 01G HMS_SEASONAL_PRICING sample rows and total
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT pricing_id, room_type_reference, season_name, seasonal_rate, COUNT(*) OVER () AS total_rows
FROM hms_seasonal_pricing
ORDER BY pricing_id;

PROMPT 01H HMS_PAYMENTS sample rows and total
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT payment_id, reservation_reference, payment_status, transaction_reference, COUNT(*) OVER () AS total_rows
FROM hms_payments
ORDER BY payment_id;

PROMPT 01I HMS_STAFF sample rows and total
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT staff_id, employee_name, job_role, supervisor_reference, COUNT(*) OVER () AS total_rows
FROM hms_staff
ORDER BY staff_id;

PROMPT 01J HMS_AUDIT_LOGS row count before demo DML
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT COUNT(*) AS audit_rows_before FROM hms_audit_logs;

PROMPT 02A Primary key - duplicate room type ID
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
BEGIN
    INSERT INTO hms_room_types (room_type_id, room_type_name)
    VALUES (1, 'Demo Unused Type Name');
    RAISE_APPLICATION_ERROR(-20990, 'Expected the statement to fail.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/

PROMPT 02B Unique constraint - duplicate room type name
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
BEGIN
    INSERT INTO hms_room_types (room_type_id, room_type_name)
    VALUES (-99, 'Single');
    RAISE_APPLICATION_ERROR(-20990, 'Expected the statement to fail.');
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/

PROMPT 02C Not null - missing room type name
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -1400);
BEGIN
    INSERT INTO hms_room_types (room_type_id, room_type_name)
    VALUES (-99, NULL);
    RAISE_APPLICATION_ERROR(-20990, 'Expected the statement to fail.');
EXCEPTION
    WHEN e_expected THEN
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/

PROMPT 02D Check constraint - zero room capacity
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -2290);
BEGIN
    INSERT INTO hms_rooms (room_number, room_type, baseline_daily_rate,
                           operational_status, room_capacity, room_readiness)
    VALUES ('DEMO-BAD-CHECK', 'Single', 120, 'Clean', 0, 'Ready');
    RAISE_APPLICATION_ERROR(-20990, 'Expected the statement to fail.');
EXCEPTION
    WHEN e_expected THEN
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/

PROMPT 02E Foreign key - unknown room type on room insert
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -2291);
BEGIN
    INSERT INTO hms_rooms (room_number, room_type, baseline_daily_rate,
                           operational_status, room_capacity, room_readiness)
    VALUES ('DEMO-BAD-FK', 'DEMO Unknown Type', 120, 'Clean', 1, 'Ready');
    RAISE_APPLICATION_ERROR(-20990, 'Expected the statement to fail.');
EXCEPTION
    WHEN e_expected THEN
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/

PROMPT 02F Foreign key - unknown room type on pricing update
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -2291);
BEGIN
    UPDATE hms_seasonal_pricing
    SET room_type_reference = 'DEMO Unknown Type'
    WHERE room_type_reference = 'Single' AND season_name = 'Winter Weekends';
    RAISE_APPLICATION_ERROR(-20990, 'Expected the statement to fail.');
EXCEPTION
    WHEN e_expected THEN
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/

PROMPT 03A Sequence - insert and show generated payment reference
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
INSERT INTO hms_payments (
    reservation_reference, payment_amount, payment_method, transaction_timestamp,
    payment_status, transaction_reference, payment_type, payment_verification_status
) VALUES (
    (SELECT r.reservation_id
     FROM hms_reservations r JOIN hms_guests g ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-451'),
    45, 'Credit', TIMESTAMP '2026-11-23 14:00:00', 'Completed',
    'PAY-' || TO_CHAR(hms_payment_ref_seq.NEXTVAL, 'TM9'), 'Deposit', 'Verified'
);

SELECT payment_id, payment_amount, transaction_reference
FROM hms_payments
WHERE reservation_reference = (
    SELECT r.reservation_id
     FROM hms_reservations r JOIN hms_guests g ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-451'
)
AND transaction_timestamp = TIMESTAMP '2026-11-23 14:00:00';

PROMPT 04A Index ix_hms_alloc_room_start - room allocation search
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT index_name, column_position, column_name
FROM user_ind_columns
WHERE index_name = 'IX_HMS_ALLOC_ROOM_START'
ORDER BY column_position;

SELECT allocation_id, reservation_reference, allocation_start_date, allocation_status
FROM hms_room_allocations
WHERE room_reference = (SELECT room_id FROM hms_rooms WHERE room_number = '101')
  AND allocation_status <> 'Cancelled'
ORDER BY allocation_start_date, allocation_id;

PROMPT 04B Index ix_hms_payment_res_time - reservation payment history
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT index_name, column_position, column_name
FROM user_ind_columns
WHERE index_name = 'IX_HMS_PAYMENT_RES_TIME'
ORDER BY column_position;

SELECT payment_id, payment_type, payment_amount, payment_status, transaction_timestamp
FROM hms_payments
WHERE reservation_reference = (
    SELECT r.reservation_id
     FROM hms_reservations r JOIN hms_guests g ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-442'
)
ORDER BY transaction_timestamp, payment_id;

PROMPT 05A Audit trigger - BEFORE room DML (expect 0 matching logs)
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT COUNT(*) AS matching_audit_rows
FROM hms_audit_logs
WHERE affected_entity = 'HMS_ROOMS'
AND COALESCE(new_value, previous_value) LIKE 'Room DEMO-TRG-AUDIT,%';

PROMPT 05B Audit trigger - DML INSERT, UPDATE and DELETE
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
INSERT INTO hms_rooms (room_number, room_type, baseline_daily_rate,
                       operational_status, room_capacity, room_readiness)
VALUES ('DEMO-TRG-AUDIT', 'Single', 120, 'Clean', 1, 'Ready');

UPDATE hms_rooms
SET operational_status = 'Maintenance',
    room_readiness = 'Awaiting Inspection'
WHERE room_number = 'DEMO-TRG-AUDIT';

DELETE FROM hms_rooms
WHERE room_number = 'DEMO-TRG-AUDIT';

PROMPT 05C Audit trigger - AFTER room DML (expect 3 matching logs)
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
COLUMN operation_type FORMAT A9
COLUMN previous_status FORMAT A55
COLUMN new_status FORMAT A55
SELECT audit_id, operation_type,
       REPLACE(previous_value, 'Room DEMO-TRG-AUDIT, ') AS previous_status,
       REPLACE(new_value, 'Room DEMO-TRG-AUDIT, ') AS new_status,
       COUNT(*) OVER () AS matching_audit_rows
FROM hms_audit_logs
WHERE affected_entity = 'HMS_ROOMS'
AND COALESCE(new_value, previous_value) LIKE 'Room DEMO-TRG-AUDIT,%'
ORDER BY audit_id;

SELECT a.audit_id, a.affected_entity, a.affected_record_identifier, a.database_user,
       TO_CHAR(a.operation_timestamp, 'YYYY-MM-DD HH24:MI:SS.FF3') AS logged_at
FROM hms_audit_logs a
WHERE affected_entity = 'HMS_ROOMS'
AND COALESCE(new_value, previous_value) LIKE 'Room DEMO-TRG-AUDIT,%'
ORDER BY a.audit_id;

PROMPT 05D Audit trigger - failed room deletion leaves no audit entry
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_room_referenced EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_room_referenced, -2292);
    v_room_id hms_rooms.room_id%TYPE;
    v_before_count NUMBER;
    v_after_count NUMBER;
BEGIN
    SELECT room_id INTO v_room_id FROM hms_rooms WHERE room_number = '101';
    SELECT COUNT(*) INTO v_before_count FROM hms_audit_logs
    WHERE affected_entity = 'HMS_ROOMS'
      AND affected_record_identifier = TO_CHAR(v_room_id, 'TM9');
    BEGIN
        DELETE FROM hms_rooms WHERE room_id = v_room_id;
        RAISE_APPLICATION_ERROR(-20990, 'A referenced room should not be deleted.');
    EXCEPTION
        WHEN e_room_referenced THEN
            DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
    END;
    SELECT COUNT(*) INTO v_after_count FROM hms_audit_logs
    WHERE affected_entity = 'HMS_ROOMS'
      AND affected_record_identifier = TO_CHAR(v_room_id, 'TM9');
    IF v_after_count <> v_before_count THEN
        RAISE_APPLICATION_ERROR(-20991, 'A failed deletion changed the audit log.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('Audit rows for room 101: before=' || v_before_count ||
                         ', after=' || v_after_count);
END;
/

PROMPT 06A Overlap trigger - BEFORE allocation insert (expect 0)
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT r.room_number, a.allocation_id, a.reservation_reference, a.allocation_status,
       TO_CHAR(a.allocation_start_date, 'YYYY-MM-DD') AS starts_on,
       TO_CHAR(a.allocation_end_date, 'YYYY-MM-DD') AS ends_on,
       COUNT(a.allocation_id) OVER () AS allocation_count
FROM hms_rooms r
LEFT JOIN hms_room_allocations a ON a.room_reference = r.room_id
WHERE r.room_number = '110'
ORDER BY a.allocation_id;

PROMPT 06B Overlap trigger - DML inserts a non-overlapping stay
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
INSERT INTO hms_room_allocations (
    reservation_reference, room_reference, allocation_start_date,
    allocation_end_date, allocation_status
) VALUES (
    (SELECT r.reservation_id
     FROM hms_reservations r JOIN hms_guests g ON g.guest_id = r.guest_reference
     WHERE g.passport_id = 'DEMO-CAN-451'),
    (SELECT room_id FROM hms_rooms WHERE room_number = '110'),
    DATE '2026-11-24', DATE '2026-11-25', 'Active'
);

PROMPT 06C Overlap trigger - AFTER accepted insert and BEFORE rejected insert (expect 1)
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT r.room_number, a.allocation_id, a.reservation_reference, a.allocation_status,
       TO_CHAR(a.allocation_start_date, 'YYYY-MM-DD') AS starts_on,
       TO_CHAR(a.allocation_end_date, 'YYYY-MM-DD') AS ends_on,
       COUNT(a.allocation_id) OVER () AS allocation_count
FROM hms_rooms r
LEFT JOIN hms_room_allocations a ON a.room_reference = r.room_id
WHERE r.room_number = '110'
ORDER BY a.allocation_id;

PROMPT 06D Overlap trigger - DML rejects a second allocation for the same dates
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -20001);
BEGIN
    INSERT INTO hms_room_allocations (
        reservation_reference, room_reference, allocation_start_date,
        allocation_end_date, allocation_status
    ) VALUES (
        (SELECT r.reservation_id
         FROM hms_reservations r JOIN hms_guests g ON g.guest_id = r.guest_reference
         WHERE g.passport_id = 'DEMO-CAN-451'),
        (SELECT room_id FROM hms_rooms WHERE room_number = '110'),
        DATE '2026-11-24', DATE '2026-11-25', 'Active'
    );
    RAISE_APPLICATION_ERROR(-20990, 'Expected the statement to fail.');
EXCEPTION
    WHEN e_expected THEN
        DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
END;
/

PROMPT 06E Overlap trigger - AFTER rejected insert (expect unchanged count of 1)
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT r.room_number, a.allocation_id, a.reservation_reference, a.allocation_status,
       TO_CHAR(a.allocation_start_date, 'YYYY-MM-DD') AS starts_on,
       TO_CHAR(a.allocation_end_date, 'YYYY-MM-DD') AS ends_on,
       COUNT(a.allocation_id) OVER () AS allocation_count
FROM hms_rooms r
LEFT JOIN hms_room_allocations a ON a.room_reference = r.room_id
WHERE r.room_number = '110'
ORDER BY a.allocation_id;

PROMPT 07A Standalone function hms_room_stay_count - return and handled error
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -20101);
    v_room_id hms_rooms.room_id%TYPE;
    v_stays NUMBER;
BEGIN
    SELECT room_id INTO v_room_id FROM hms_rooms WHERE room_number = '101';
    v_stays := hms_room_stay_count(v_room_id);
    IF v_stays <> 2 THEN
        RAISE_APPLICATION_ERROR(-20991, 'Expected two sample stays for room 101.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('Room 101 stay count: ' || v_stays);
    BEGIN
        v_stays := hms_room_stay_count(-1);
        RAISE_APPLICATION_ERROR(-20990, 'Expected the call to fail.');
    EXCEPTION
        WHEN e_expected THEN
            DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
    END;
END;
/

PROMPT 07B Standalone function hms_payment_state - return and handled error
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -20102);
    v_payment_id hms_payments.payment_id%TYPE;
    v_status hms_payments.payment_status%TYPE;
BEGIN
    SELECT p.payment_id INTO v_payment_id
    FROM hms_payments p
    JOIN hms_reservations r ON r.reservation_id = p.reservation_reference
    JOIN hms_guests g ON g.guest_id = r.guest_reference
    WHERE g.passport_id = 'DEMO-CAN-442' AND p.payment_type = 'Final Payment';
    v_status := hms_payment_state(v_payment_id);
    DBMS_OUTPUT.PUT_LINE('Final payment status: ' || v_status);
    BEGIN
        v_status := hms_payment_state(-1);
        RAISE_APPLICATION_ERROR(-20990, 'Expected the call to fail.');
    EXCEPTION
        WHEN e_expected THEN
            DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
    END;
END;
/

PROMPT 08A Standalone procedure hms_list_res_payments - explicit cursor and handled error
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -20106);
    v_reservation_id hms_reservations.reservation_id%TYPE;
    v_payment_count NUMBER;
BEGIN
    SELECT r.reservation_id INTO v_reservation_id
    FROM hms_reservations r JOIN hms_guests g ON g.guest_id = r.guest_reference
    WHERE g.passport_id = 'DEMO-CAN-442';
    hms_list_res_payments(v_reservation_id, v_payment_count);
    IF v_payment_count <> 2 THEN
        RAISE_APPLICATION_ERROR(-20991, 'Expected two sample payments for this reservation.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('Payment rows processed: ' || v_payment_count);
    BEGIN
        hms_list_res_payments(-1, v_payment_count);
        RAISE_APPLICATION_ERROR(-20990, 'Expected the call to fail.');
    EXCEPTION
        WHEN e_expected THEN
            DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
    END;
END;
/

PROMPT 08B Standalone procedure hms_assign_payment_ref - sequence UPDATE and validation error
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -20103);
    v_payment_id hms_payments.payment_id%TYPE;
    v_pending_id hms_payments.payment_id%TYPE;
    v_reference hms_payments.transaction_reference%TYPE;
    v_stored_ref hms_payments.transaction_reference%TYPE;
BEGIN
    SELECT p.payment_id INTO v_payment_id
    FROM hms_payments p
    JOIN hms_reservations r ON r.reservation_id = p.reservation_reference
    JOIN hms_guests g ON g.guest_id = r.guest_reference
    WHERE g.passport_id = 'DEMO-CAN-442' AND p.payment_type = 'Final Payment';
    SELECT p.payment_id INTO v_pending_id
    FROM hms_payments p
    JOIN hms_reservations r ON r.reservation_id = p.reservation_reference
    JOIN hms_guests g ON g.guest_id = r.guest_reference
    WHERE g.passport_id = 'DEMO-CAN-447' AND p.payment_type = 'Deposit';
    SELECT transaction_reference INTO v_stored_ref FROM hms_payments WHERE payment_id = v_payment_id;
    DBMS_OUTPUT.PUT_LINE('Before UPDATE: ' || NVL(v_stored_ref, '<none>'));
    hms_assign_payment_ref(v_payment_id, v_reference);
    SELECT transaction_reference INTO v_stored_ref FROM hms_payments WHERE payment_id = v_payment_id;
    IF v_stored_ref IS NULL OR v_reference IS NULL OR v_stored_ref <> v_reference THEN
        RAISE_APPLICATION_ERROR(-20991, 'Returned reference does not match the updated row.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('After UPDATE, stored reference: ' || v_stored_ref);
    BEGIN
        hms_assign_payment_ref(v_pending_id, v_reference);
        RAISE_APPLICATION_ERROR(-20990, 'Expected the call to fail.');
    EXCEPTION
        WHEN e_expected THEN
            DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
    END;
END;
/

PROMPT 09 Package specification and body status
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'HMS_OPERATIONS'
  AND object_type IN ('PACKAGE', 'PACKAGE BODY')
ORDER BY object_type;

PROMPT 09A Package hms_operations.room_stay_count - public constant and private ID validation
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -20110);
    v_room_id hms_rooms.room_id%TYPE;
    v_stays NUMBER;
BEGIN
    SELECT room_id INTO v_room_id FROM hms_rooms WHERE room_number = '101';
    v_stays := hms_operations.room_stay_count(v_room_id);
    DBMS_OUTPUT.PUT_LINE('Public Hms_Operations.C_MIN_ID: ' || hms_operations.c_min_id);
    DBMS_OUTPUT.PUT_LINE('Packaged room stay count: ' || v_stays);
    BEGIN
        v_stays := hms_operations.room_stay_count(0);
        RAISE_APPLICATION_ERROR(-20990, 'Expected the call to fail.');
    EXCEPTION
        WHEN e_expected THEN
            DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
    END;
END;
/

PROMPT 09B Package hms_operations.payment_state - return and private ID validation
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -20110);
    v_payment_id hms_payments.payment_id%TYPE;
    v_status hms_payments.payment_status%TYPE;
BEGIN
    SELECT p.payment_id INTO v_payment_id
    FROM hms_payments p
    JOIN hms_reservations r ON r.reservation_id = p.reservation_reference
    JOIN hms_guests g ON g.guest_id = r.guest_reference
    WHERE g.passport_id = 'DEMO-CAN-447' AND p.payment_type = 'Deposit';
    v_status := hms_operations.payment_state(v_payment_id);
    DBMS_OUTPUT.PUT_LINE('Packaged payment status: ' || v_status);
    BEGIN
        v_status := hms_operations.payment_state(0);
        RAISE_APPLICATION_ERROR(-20990, 'Expected the call to fail.');
    EXCEPTION
        WHEN e_expected THEN
            DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
    END;
END;
/

PROMPT 09C Package hms_operations.list_res_payments - cursor and private ID validation
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -20110);
    v_reservation_id hms_reservations.reservation_id%TYPE;
    v_payment_count NUMBER;
BEGIN
    SELECT r.reservation_id INTO v_reservation_id
    FROM hms_reservations r JOIN hms_guests g ON g.guest_id = r.guest_reference
    WHERE g.passport_id = 'DEMO-CAN-442';
    hms_operations.list_res_payments(v_reservation_id, v_payment_count);
    DBMS_OUTPUT.PUT_LINE('Packaged payment rows processed: ' || v_payment_count);
    BEGIN
        hms_operations.list_res_payments(0, v_payment_count);
        RAISE_APPLICATION_ERROR(-20990, 'Expected the call to fail.');
    EXCEPTION
        WHEN e_expected THEN
            DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
    END;
END;
/

PROMPT 09D Package hms_operations.assign_payment_ref - UPDATE and private ID validation
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
DECLARE
    e_expected EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_expected, -20110);
    v_payment_id hms_payments.payment_id%TYPE;
    v_reference hms_payments.transaction_reference%TYPE;
BEGIN
    SELECT p.payment_id INTO v_payment_id
    FROM hms_payments p
    JOIN hms_reservations r ON r.reservation_id = p.reservation_reference
    JOIN hms_guests g ON g.guest_id = r.guest_reference
    WHERE g.passport_id = 'DEMO-CAN-445' AND p.payment_type = 'Deposit';
    hms_operations.assign_payment_ref(v_payment_id, v_reference);
    DBMS_OUTPUT.PUT_LINE('Packaged procedure assigned: ' || v_reference);
    BEGIN
        hms_operations.assign_payment_ref(0, v_reference);
        RAISE_APPLICATION_ERROR(-20990, 'Expected the call to fail.');
    EXCEPTION
        WHEN e_expected THEN
            DBMS_OUTPUT.PUT_LINE('Expected error: ' || SQLERRM);
    END;
END;
/

PROMPT 10 ROLLBACK and verify cleanup
SELECT USER AS connected_as, TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_on FROM dual;
ROLLBACK TO SAVEPOINT hms_demo_start;

SELECT COUNT(*) AS demo_audit_rows_after_rollback
FROM hms_audit_logs
WHERE affected_entity = 'HMS_ROOMS'
  AND COALESCE(new_value, previous_value) LIKE 'Room DEMO-TRG-AUDIT,%';

SELECT COUNT(*) AS demo_allocations_after_rollback
FROM hms_room_allocations a JOIN hms_rooms r ON r.room_id = a.room_reference
WHERE r.room_number = '110'
  AND a.allocation_start_date = DATE '2026-11-24';

WHENEVER SQLERROR CONTINUE NONE
SET ECHO OFF
