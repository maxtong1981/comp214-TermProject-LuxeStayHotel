import oracledb from 'oracledb';
import { select } from './hotel.mjs';

function inputError(message, status = 400) {
  return Object.assign(new Error(message), { status });
}

function stayDates(checkIn, checkOut) {
  function parse(value) {
    if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value) || value.startsWith('0000')) {
      throw inputError('Choose valid check-in and check-out dates.');
    }
    const time = Date.parse(value + 'T00:00:00Z');
    if (!Number.isFinite(time) || new Date(time).toISOString().slice(0, 10) !== value) {
      throw inputError('Choose valid check-in and check-out dates.');
    }
    return time;
  }
  const nights = (parse(checkOut) - parse(checkIn)) / 86400000;
  if (nights < 1) throw inputError('Check-out must be after check-in.');
  return { checkIn, checkOut, nights };
}

export async function availableRooms(connection, checkIn, checkOut) {
  const stay = stayDates(checkIn, checkOut);
  const rows = await select(connection, `
    SELECT r.room_id AS id, r.room_number AS room, r.room_type, r.room_capacity AS capacity,
           r.baseline_daily_rate AS nightly_rate
    FROM hms_rooms r
    WHERE r.operational_status NOT IN ('Maintenance', 'Unavailable')
      AND NOT EXISTS (
        SELECT 1 FROM hms_room_allocations a
        WHERE a.room_reference = r.room_id AND a.allocation_status <> 'Cancelled'
          AND a.allocation_start_date < TO_DATE(:checkOut, 'YYYY-MM-DD')
          AND a.allocation_end_date > TO_DATE(:checkIn, 'YYYY-MM-DD')
      )
    ORDER BY r.room_number, r.room_id`, { checkIn, checkOut }, 0);
  return { nights: stay.nights, rooms: rows.map(row => ({
    ...row, totalCents: Math.round(row.NIGHTLY_RATE * 100) * stay.nights
  })) };
}

export async function createReservation(connection, body) {
  const { guestId, roomId, quotedTotalCents, checkIn, checkOut } = body ?? {};
  const { nights } = stayDates(checkIn, checkOut);
  for (const [value, label] of [[guestId, 'guest'], [roomId, 'room']]) {
    if (!Number.isSafeInteger(value) || value < 1) throw inputError('Choose a ' + label + '.');
  }
  if (!Number.isSafeInteger(quotedTotalCents) || quotedTotalCents < 0) {
    throw inputError('Look up available rooms to get a current quote.');
  }

  try {
    const [room] = await select(connection, `
      SELECT baseline_daily_rate AS nightly_rate, operational_status AS status
      FROM hms_rooms WHERE room_id = :roomId FOR UPDATE WAIT 2`, { roomId });
    if (!room || ['Maintenance', 'Unavailable'].includes(room.STATUS)) {
      throw inputError('This room is unavailable. Search again and choose another room.', 409);
    }
    const totalCents = Math.round(room.NIGHTLY_RATE * 100) * nights;
    if (quotedTotalCents !== totalCents) throw inputError('The room rate changed. Search again for an updated quote.', 409);
    if (totalCents > 9999999999) throw inputError('The stay total exceeds the amount Oracle can store.');

    const reservation = await connection.execute(`
      INSERT INTO hms_reservations (guest_reference, check_in_date, check_out_date, reservation_status,
        total_deposit_paid, booking_source, total_reservation_amount, booking_validation_status)
      VALUES (:guestId, TO_DATE(:checkIn, 'YYYY-MM-DD'), TO_DATE(:checkOut, 'YYYY-MM-DD'),
              'Booked', 0, 'Front Desk', :total, 'Validated')
      RETURNING reservation_id INTO :reservationId`, {
      guestId, checkIn, checkOut, total: totalCents / 100,
      reservationId: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
    });

    const [id] = reservation.outBinds.reservationId;
    await connection.execute(`
      INSERT INTO hms_room_allocations
        (reservation_reference, room_reference, allocation_start_date, allocation_end_date, allocation_status)
      VALUES (:id, :roomId, TO_DATE(:checkIn, 'YYYY-MM-DD'), TO_DATE(:checkOut, 'YYYY-MM-DD'), 'Active')`,
    { id, roomId, checkIn, checkOut });
    await connection.commit();
    return { id };
  } catch (error) {
    await connection.rollback();
    if (error.errorNum === 2291) throw inputError('The guest or room is no longer available. Refresh and try again.', 409);
    if (error.errorNum === 30006) throw inputError('The room is being updated. Search again in a moment.', 409);
    throw error;
  }
}
