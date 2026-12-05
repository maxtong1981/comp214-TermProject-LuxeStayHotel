/*
Group: TBD (confirm the registered group name)
Members: Malachi, Nevan, Jazeel, Wei (confirm full names and student IDs)
File: 16_triggers.sql
Prerequisites: hms_rooms (including allocation_revision), hms_room_allocations, hms_audit_logs
*/
DROP TRIGGER trg_hms_rooms_audit;
DROP TRIGGER trg_hms_allocation_no_overlap;
CREATE OR REPLACE TRIGGER trg_hms_rooms_audit
AFTER INSERT OR UPDATE OF room_number, room_type, baseline_daily_rate,
    operational_status, room_capacity, amenities, room_readiness,
    last_maintenance_date, maintenance_notes OR DELETE ON hms_rooms
FOR EACH ROW
DECLARE
    v_room_id    hms_rooms.room_id%TYPE;
    v_operation  hms_audit_logs.operation_type%TYPE;
    v_previous   hms_audit_logs.previous_value%TYPE;
    v_new        hms_audit_logs.new_value%TYPE;

    FUNCTION room_status(
        p_number    hms_rooms.room_number%TYPE,
        p_status    hms_rooms.operational_status%TYPE,
        p_readiness hms_rooms.room_readiness%TYPE
    ) RETURN VARCHAR2 IS
    BEGIN
        RETURN 'Room ' || p_number || ', status: ' || p_status ||
               ', readiness: ' || p_readiness;
    END room_status;
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
        v_room_id := :NEW.room_id;
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
        v_room_id := :NEW.room_id;
    ELSE
        v_operation := 'DELETE';
        v_room_id := :OLD.room_id;
    END IF;

    IF NOT INSERTING THEN
        v_previous := room_status(:OLD.room_number, :OLD.operational_status, :OLD.room_readiness);
    END IF;

    IF NOT DELETING THEN
        v_new := room_status(:NEW.room_number, :NEW.operational_status, :NEW.room_readiness);
    END IF;

    INSERT INTO hms_audit_logs (
        affected_entity, operation_type, affected_record_identifier,
        previous_value, new_value, database_user, audit_severity
    ) VALUES (
        'HMS_ROOMS', v_operation, TO_CHAR(v_room_id, 'TM9'),
        v_previous, v_new, SYS_CONTEXT('USERENV', 'SESSION_USER'), 'Normal'
    );
END trg_hms_rooms_audit;
/

CREATE OR REPLACE TRIGGER trg_hms_allocation_no_overlap
FOR INSERT OR UPDATE OF room_reference, allocation_start_date,
    allocation_end_date, allocation_status ON hms_room_allocations
COMPOUND TRIGGER
    TYPE room_check IS RECORD (
        room_id hms_rooms.room_id%TYPE,
        expected_revision hms_rooms.allocation_revision%TYPE
    );
    TYPE room_checks_by_key IS TABLE OF room_check INDEX BY VARCHAR2(40);
    g_rooms room_checks_by_key;

    AFTER EACH ROW IS
        v_room room_check;
    BEGIN
        IF :NEW.allocation_status <> 'Cancelled' THEN
            v_room.room_id := :NEW.room_reference;
            g_rooms(TO_CHAR(v_room.room_id, 'TM9')) := v_room;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_key       VARCHAR2(40);
        v_room_id   hms_rooms.room_id%TYPE;
        v_revision  hms_rooms.allocation_revision%TYPE;
        v_conflict  PLS_INTEGER;
    BEGIN
        v_key := g_rooms.FIRST;
        WHILE v_key IS NOT NULL LOOP
            v_room_id := g_rooms(v_key).room_id;

            SELECT allocation_revision
              INTO v_revision
              FROM hms_rooms
             WHERE room_id = v_room_id;

            g_rooms(v_key).expected_revision := v_revision;

            SELECT COUNT(*)
              INTO v_conflict
              FROM hms_room_allocations a
              JOIN hms_room_allocations b
                ON b.room_reference = a.room_reference
               AND b.allocation_id > a.allocation_id
               AND b.allocation_start_date < a.allocation_end_date
               AND b.allocation_end_date > a.allocation_start_date
             WHERE a.room_reference = v_room_id
               AND a.allocation_status <> 'Cancelled'
               AND b.allocation_status <> 'Cancelled'
               AND ROWNUM = 1;

            IF v_conflict = 1 THEN
                RAISE_APPLICATION_ERROR(-20001,
                    'Overlapping allocations for room ID ' || v_key ||
                    '. Choose a different room or date range.');
            END IF;

            v_key := g_rooms.NEXT(v_key);
        END LOOP;

        v_key := g_rooms.FIRST;
        WHILE v_key IS NOT NULL LOOP
            v_room_id := g_rooms(v_key).room_id;
            v_revision := g_rooms(v_key).expected_revision;

            -- Serialize checks for this room and reject a stale statement snapshot.
            UPDATE hms_rooms
               SET allocation_revision = allocation_revision + 1
             WHERE room_id = v_room_id
               AND allocation_revision = v_revision;

            IF SQL%ROWCOUNT = 0 THEN
                RAISE_APPLICATION_ERROR(-20002,
                    'Concurrent allocation change for room ID ' || v_key ||
                    '. Retry the transaction.');
            END IF;

            v_key := g_rooms.NEXT(v_key);
        END LOOP;
    END AFTER STATEMENT;
END trg_hms_allocation_no_overlap;
/
