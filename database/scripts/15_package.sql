/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 15_package.sql
Scope: Public API for allocation counts, payment history and payment references.
*/
DROP PACKAGE BODY hms_operations;
DROP PACKAGE hms_operations;
CREATE OR REPLACE PACKAGE hms_operations AS
    c_min_id CONSTANT PLS_INTEGER := 1;

    PROCEDURE list_res_payments (
        p_reservation_id IN hms_reservations.reservation_id%TYPE,
        p_payment_count OUT NUMBER
    );

    PROCEDURE assign_payment_ref (
        p_payment_id IN hms_payments.payment_id%TYPE,
        p_reference OUT hms_payments.transaction_reference%TYPE
    );

    FUNCTION room_stay_count (
        p_room_id IN hms_rooms.room_id%TYPE
    ) RETURN NUMBER;

    FUNCTION payment_state (
        p_payment_id IN hms_payments.payment_id%TYPE
    ) RETURN VARCHAR2;
END hms_operations;
/

CREATE OR REPLACE PACKAGE BODY hms_operations AS
    e_invalid_id EXCEPTION;

    PROCEDURE require_valid_id(p_id IN NUMBER) IS
    BEGIN
        IF p_id IS NULL OR p_id < c_min_id OR p_id <> TRUNC(p_id) THEN
            RAISE e_invalid_id;
        END IF;
    END require_valid_id;

    PROCEDURE list_res_payments (
        p_reservation_id IN hms_reservations.reservation_id%TYPE,
        p_payment_count OUT NUMBER
    ) IS
    BEGIN
        require_valid_id(p_reservation_id);
        hms_list_res_payments(p_reservation_id, p_payment_count);
    EXCEPTION
        WHEN e_invalid_id THEN
            RAISE_APPLICATION_ERROR(-20110, 'Reservation ID must be a positive whole number.');
    END list_res_payments;

    PROCEDURE assign_payment_ref (
        p_payment_id IN hms_payments.payment_id%TYPE,
        p_reference OUT hms_payments.transaction_reference%TYPE
    ) IS
    BEGIN
        require_valid_id(p_payment_id);
        hms_assign_payment_ref(p_payment_id, p_reference);
    EXCEPTION
        WHEN e_invalid_id THEN
            RAISE_APPLICATION_ERROR(-20110, 'Payment ID must be a positive whole number.');
    END assign_payment_ref;

    FUNCTION room_stay_count (
        p_room_id IN hms_rooms.room_id%TYPE
    ) RETURN NUMBER IS
    BEGIN
        require_valid_id(p_room_id);
        RETURN hms_room_stay_count(p_room_id);
    EXCEPTION
        WHEN e_invalid_id THEN
            RAISE_APPLICATION_ERROR(-20110, 'Room ID must be a positive whole number.');
    END room_stay_count;

    FUNCTION payment_state (
        p_payment_id IN hms_payments.payment_id%TYPE
    ) RETURN VARCHAR2 IS
    BEGIN
        require_valid_id(p_payment_id);
        RETURN hms_payment_state(p_payment_id);
    EXCEPTION
        WHEN e_invalid_id THEN
            RAISE_APPLICATION_ERROR(-20110, 'Payment ID must be a positive whole number.');
    END payment_state;
END hms_operations;
/
