/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 14_procedures.sql
Scope: Reservation payment history and payment reference assignment.
*/
DROP PROCEDURE hms_list_res_payments;
DROP PROCEDURE hms_assign_payment_ref;
CREATE OR REPLACE PROCEDURE hms_list_res_payments (
    p_reservation_id IN hms_reservations.reservation_id%TYPE,
    p_payment_count OUT NUMBER
) IS
    CURSOR reservation_payments IS
        SELECT payment_id, payment_type, payment_amount, payment_status,
               transaction_timestamp, transaction_reference
          FROM hms_payments
         WHERE reservation_reference = p_reservation_id
         ORDER BY transaction_timestamp, payment_id;
    v_status hms_reservations.reservation_status%TYPE;
BEGIN
    SELECT reservation_status
      INTO v_status
      FROM hms_reservations
     WHERE reservation_id = p_reservation_id;

    DBMS_OUTPUT.PUT_LINE('Reservation ' || p_reservation_id || ' (' || v_status || ')');
    p_payment_count := 0;
    FOR payment IN reservation_payments LOOP
        p_payment_count := p_payment_count + 1;
        DBMS_OUTPUT.PUT_LINE(
            'Payment ' || payment.payment_id || ', ' || payment.payment_type ||
            ': ' || payment.payment_amount || ' (' || payment.payment_status || '), ' ||
            TO_CHAR(payment.transaction_timestamp, 'YYYY-MM-DD HH24:MI') ||
            ', reference: ' || NVL(payment.transaction_reference, 'unassigned')
        );
    END LOOP;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20106, 'Reservation ID does not exist.');
END hms_list_res_payments;
/

CREATE OR REPLACE PROCEDURE hms_assign_payment_ref (
    p_payment_id IN hms_payments.payment_id%TYPE,
    p_reference OUT hms_payments.transaction_reference%TYPE
) IS
    e_payment_changed EXCEPTION;
    e_missing_payment EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_missing_payment, -20102);
    v_current_ref hms_payments.transaction_reference%TYPE;
BEGIN
    IF hms_payment_state(p_payment_id) <> 'Completed' THEN
        RAISE_APPLICATION_ERROR(-20103, 'Only completed payments can receive an internal reference.');
    END IF;

    SELECT transaction_reference
      INTO v_current_ref
      FROM hms_payments
     WHERE payment_id = p_payment_id;

    IF v_current_ref IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(-20104, 'This payment already has a transaction reference.');
    END IF;

    -- Validate again in the UPDATE in case another session changes the payment.
    UPDATE hms_payments
       SET transaction_reference = 'PAY-' || TO_CHAR(hms_payment_ref_seq.NEXTVAL, 'TM9')
     WHERE payment_id = p_payment_id
       AND payment_status = 'Completed'
       AND transaction_reference IS NULL
     RETURNING transaction_reference INTO p_reference;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_payment_changed;
    END IF;
EXCEPTION
    WHEN e_missing_payment OR NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20102, 'Payment ID does not exist.');
    WHEN e_payment_changed THEN
        RAISE_APPLICATION_ERROR(-20105, 'The payment changed. Reload it before trying again.');
END hms_assign_payment_ref;
/
