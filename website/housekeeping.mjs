import oracledb from 'oracledb';
import { select } from './hotel.mjs';

function invalid(message, status = 400) {
  return Object.assign(new Error(message), { status });
}

function taskFields(body) {
  const { staffId, schedule, priority, shift } = body ?? {};
  if (staffId !== null && (!Number.isSafeInteger(staffId) || staffId < 1)) {
    throw invalid('Choose an employee or leave the task unassigned.');
  }
  const date = new Date(schedule + ':00Z');
  if (typeof schedule !== 'string' || !/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/.test(schedule) ||
      schedule.startsWith('0000') || !Number.isFinite(date.getTime()) || date.toISOString().slice(0, 16) !== schedule) {
    throw invalid('Enter a valid scheduled date and time.');
  }
  if (!['Normal', 'High', 'Urgent'].includes(priority)) throw invalid('Choose a valid priority.');
  if (shift !== null && !['Morning', 'Evening', 'Night'].includes(shift)) throw invalid('Choose a valid shift.');
  return { staffId, schedule, priority, shift };
}

async function validateAssignee(connection, staffId, currentStaffId = null) {
  if (staffId === null || staffId === currentStaffId) return;
  const [employee] = await select(connection,
    "SELECT staff_id FROM hms_staff WHERE staff_id = :staffId AND employment_status = 'Active'", { staffId });
  if (!employee) throw invalid('Choose an active employee from the Staff directory.');
}

function handleReferenceError(error) {
  if (error.errorNum === 2291) throw invalid('The room or assigned employee is no longer available.', 409);
  throw error;
}

export async function createTask(connection, body) {
  const fields = taskFields(body);
  const roomId = body?.roomId;
  if (!Number.isSafeInteger(roomId) || roomId < 1) throw invalid('Choose a room.');
  await validateAssignee(connection, fields.staffId);
  try {
    const result = await connection.execute(`
      INSERT INTO hms_housekeeping_attendance
        (room_reference, assigned_staff_reference, cleaning_schedule, cleaning_status,
         inspection_status, task_priority, shift_assignment)
      VALUES (:roomId, :staffId, TO_TIMESTAMP(:schedule, 'YYYY-MM-DD"T"HH24:MI'),
              'Pending', 'Pending', :priority, :shift)
      RETURNING housekeeping_id INTO :newId`, {
      ...fields, roomId, newId: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
    });
    await connection.commit();
    return { id: result.outBinds.newId[0] };
  } catch (error) {
    handleReferenceError(error);
  }
}

const nextCleaning = { 'Pending': 'In Progress', 'In Progress': 'Completed' };

export async function updateTask(connection, id, body) {
  const fields = taskFields(body);
  const { cleaning, inspection, expectedCleaning } = body;
  if (!['Pending', 'In Progress', 'Completed'].includes(cleaning)) throw invalid('Choose a valid cleaning status.');
  if (inspection !== null && !['Pending', 'Passed', 'Failed'].includes(inspection)) {
    throw invalid('Choose a valid inspection result.');
  }
  try {
    const [current] = await select(connection, `
      SELECT cleaning_status AS cleaning, inspection_status AS inspection, assigned_staff_reference AS staff_id
      FROM hms_housekeeping_attendance WHERE housekeeping_id = :id FOR UPDATE WAIT 2`, { id });
    if (!current) throw invalid('This housekeeping task no longer exists.', 404);
    if (expectedCleaning !== current.CLEANING) throw invalid('The cleaning status changed. Refresh the page and try again.', 409);
    if (cleaning !== current.CLEANING && cleaning !== nextCleaning[current.CLEANING]) {
      throw invalid('Move the task from Pending to In Progress, then to Completed.', 409);
    }
    if (cleaning !== 'Completed' && inspection !== current.INSPECTION) {
      throw invalid('Complete cleaning before recording an inspection result.');
    }
    await validateAssignee(connection, fields.staffId, current.STAFF_ID);
    await connection.execute(`
      UPDATE hms_housekeeping_attendance
         SET assigned_staff_reference = :staffId,
             cleaning_schedule = CASE WHEN TO_CHAR(cleaning_schedule, 'YYYY-MM-DD"T"HH24:MI') = :schedule
               THEN cleaning_schedule ELSE TO_TIMESTAMP(:schedule, 'YYYY-MM-DD"T"HH24:MI') END,
             completion_timestamp = CASE WHEN :cleaning = 'Completed' AND cleaning_status <> 'Completed'
               THEN CAST(SYSTIMESTAMP AT TIME ZONE 'America/Toronto' AS TIMESTAMP) ELSE completion_timestamp END,
             cleaning_status = :cleaning, inspection_status = :inspection,
             task_priority = :priority, shift_assignment = :shift
       WHERE housekeeping_id = :id`, { ...fields, cleaning, inspection, id });
    await connection.commit();
    return { id };
  } catch (error) {
    await connection.rollback();
    handleReferenceError(error);
  }
}
