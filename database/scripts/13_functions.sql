/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 13_functions.sql
Scope: Room allocation counts and payment status lookup.
*/

CREATE OR REPLACE FUNCTION hms_room_stay_count (
    p_room_id IN hms_rooms.room_id%TYPE
) RETURN NUMBER IS
    v_stay_count NUMBER;
BEGIN
    SELECT COUNT(a.allocation_id)
      INTO v_stay_count
      FROM hms_rooms r
      LEFT JOIN hms_room_allocations a
        ON a.room_reference = r.room_id
       AND a.allocation_status <> 'Cancelled'
     WHERE r.room_id = p_room_id
     GROUP BY r.room_id;

    RETURN v_stay_count;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20101, 'Room ID does not exist.');
END hms_room_stay_count;
/

CREATE OR REPLACE FUNCTION hms_payment_state (
    p_payment_id IN hms_payments.payment_id%TYPE
) RETURN VARCHAR2 IS
    v_status hms_payments.payment_status%TYPE;
BEGIN
    SELECT payment_status
      INTO v_status
      FROM hms_payments
     WHERE payment_id = p_payment_id;

    RETURN v_status;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20102, 'Payment ID does not exist.');
END hms_payment_state;
/
