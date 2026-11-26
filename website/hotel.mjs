import oracledb from 'oracledb';

export async function select(connection, sql, binds = {}, maxRows = 250) {
  return (await connection.execute(sql, binds, { outFormat: oracledb.OUT_FORMAT_OBJECT, maxRows })).rows;
}

export async function bookings(connection) {
  const reservations = await select(connection, `
    SELECT b.reservation_id AS id, g.guest_id, g.profile_names AS guest, g.membership_level AS membership,
           g.loyalty_points AS points, TO_CHAR(b.check_in_date, 'YYYY-MM-DD') AS check_in,
           TO_CHAR(b.check_out_date, 'YYYY-MM-DD') AS check_out, b.reservation_status AS status,
           b.total_reservation_amount AS total
    FROM hms_reservations b JOIN hms_guests g ON g.guest_id = b.guest_reference
    ORDER BY b.reservation_id DESC`);
  const pricing = await select(connection, `
    SELECT t.room_type_name AS room_type, p.season_name AS season, p.pricing_period AS period,
           p.seasonal_rate AS rate, p.minimum_stay_requirement AS minimum_stay, p.pricing_validity AS status
    FROM hms_room_types t LEFT JOIN hms_seasonal_pricing p ON p.room_type_reference = t.room_type_name
    ORDER BY t.room_type_name, p.pricing_priority DESC, p.pricing_id`);
  const guests = await select(connection, `
    SELECT guest_id AS id, profile_names AS name, membership_level AS membership
    FROM hms_guests ORDER BY profile_names, guest_id`, {}, 0);
  return { reservations, pricing, guests };
}

const outNumber = { dir: oracledb.BIND_OUT, type: oracledb.NUMBER };
const outString = { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 2048 };

export async function reservation(connection, id) {
  const result = await connection.execute(
    'BEGIN hms_operations.list_res_payments(:id, :total); END;',
    { id, total: outNumber }
  );
  const allocations = await select(connection, `
    SELECT r.room_number AS room, r.room_type AS room_type,
           TO_CHAR(a.allocation_start_date, 'YYYY-MM-DD') AS starts,
           TO_CHAR(a.allocation_end_date, 'YYYY-MM-DD') AS ends, a.allocation_status AS status
    FROM hms_room_allocations a JOIN hms_rooms r ON r.room_id = a.room_reference
    WHERE a.reservation_reference = :id ORDER BY a.allocation_start_date, a.allocation_id`, { id });
  const payments = await select(connection, `
    SELECT payment_id AS id, payment_type AS kind, payment_amount AS amount,
           payment_status AS status, transaction_reference AS reference, outstanding_balance AS balance
    FROM hms_payments WHERE reservation_reference = :id ORDER BY transaction_timestamp, payment_id`, { id });
  return { paymentCount: result.outBinds.total, allocations, payments };
}

export async function checkout(connection, id, assign) {
  if (assign) {
    const result = await connection.execute(
      'BEGIN hms_operations.assign_payment_ref(:id, :value); END;',
      { id, value: outString }
    );
    await connection.commit();
    return { value: result.outBinds.value };
  }
  const result = await connection.execute(
    'BEGIN :value := hms_operations.payment_state(:id); END;',
    { id, value: outString }
  );
  return { value: result.outBinds.value };
}

export async function countStays(connection, id) {
  const result = await connection.execute(
    'BEGIN :value := hms_operations.room_stay_count(:id); END;',
    { id, value: outNumber }
  );
  return { value: result.outBinds.value };
}

const auditColumns = `
  SELECT audit_id AS id, affected_entity AS entity, affected_record_identifier AS record_id,
         operation_type AS operation, TO_CHAR(operation_timestamp, 'YYYY-MM-DD HH24:MI:SS') AS recorded_at,
         previous_value AS before_value, new_value AS after_value
  FROM hms_audit_logs`;

export async function operations(connection) {
  const rooms = await select(connection, `
    SELECT room_id AS id, room_number AS room, room_type AS room_type, room_capacity AS capacity,
           operational_status AS status, room_readiness AS readiness
    FROM hms_rooms ORDER BY room_number`, {}, 0);
  const housekeeping = await select(connection, `
    SELECT h.housekeeping_id AS id, r.room_number AS room, s.employee_name AS staff,
           h.assigned_staff_reference AS staff_id,
           TO_CHAR(h.cleaning_schedule, 'YYYY-MM-DD HH24:MI') AS schedule,
           TO_CHAR(h.completion_timestamp, 'YYYY-MM-DD HH24:MI:SS') AS completed_at,
           h.shift_assignment AS shift, h.cleaning_status AS cleaning, h.inspection_status AS inspection,
           h.employee_attendance AS attendance, h.task_priority AS priority
    FROM hms_housekeeping_attendance h
    JOIN hms_rooms r ON r.room_id = h.room_reference
    LEFT JOIN hms_staff s ON s.staff_id = h.assigned_staff_reference
    ORDER BY h.cleaning_schedule DESC, h.housekeeping_id DESC`, {}, 0);
  const audit = await select(connection, auditColumns + ' ORDER BY audit_id DESC FETCH FIRST 25 ROWS ONLY');
  const staff = await select(connection, `
    SELECT staff_id AS id, employee_name AS name, job_role AS role, employment_status AS status
    FROM hms_staff ORDER BY employee_name, staff_id`, {}, 0);
  return { rooms, housekeeping, staff, audit };
}

export async function saveRoomStatus(connection, id, status) {
  try {
    const [room] = await select(connection, `
      SELECT operational_status AS status FROM hms_rooms WHERE room_id = :id FOR UPDATE WAIT 2`, { id });
    if (!room || room.STATUS === status) {
      throw Object.assign(new Error(room ? 'Choose a different operational status.' : 'Room not found.'), { status: 400 });
    }
    const [previous] = await select(connection, 'SELECT NVL(MAX(audit_id), 0) AS id FROM hms_audit_logs');
    await connection.execute('UPDATE hms_rooms SET operational_status = :status WHERE room_id = :id', { id, status });
    const [audit] = await select(connection, auditColumns + `
      WHERE audit_id > :previous AND affected_entity = 'HMS_ROOMS'
        AND affected_record_identifier = TO_CHAR(:id)
      ORDER BY audit_id DESC FETCH FIRST 1 ROW ONLY`, { id, previous: previous.ID });
    if (!audit) throw Object.assign(new Error('The update did not generate a room audit record.'), { status: 409 });
    await connection.commit();
    return { before: room.STATUS, after: status, audit };
  } catch (error) {
    await connection.rollback();
    throw error;
  }
}
