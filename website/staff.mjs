import oracledb from 'oracledb';

function badInput(message) {
  return Object.assign(new Error(message), { status: 400 });
}

function staffFields(body, id) {
  function field(key, label, max, required = false) {
    if (body?.[key] != null && typeof body[key] !== 'string') throw badInput(label + ' must be text.');
    const value = body?.[key]?.trim() || null;
    if (required && !value) throw badInput(label + ' is required.');
    if (value && Buffer.byteLength(value) > max) throw badInput(label + ' is too long for Oracle.');
    return value;
  }
  function number(key, label, min, max = Number.MAX_SAFE_INTEGER) {
    const value = body?.[key];
    if (value == null || value === '') return null;
    if (!Number.isSafeInteger(value) || value < min || value > max) {
      throw badInput(label + ' must be a whole number between ' + min + ' and ' + max + '.');
    }
    return value;
  }
  const status = field('status', 'Employment status', 20, true);
  if (!['Active', 'Inactive'].includes(status)) throw badInput('Select Active or Inactive.');
  const hireDate = field('hireDate', 'Hire date', 10, true);
  const parsedDate = new Date(hireDate + 'T00:00:00Z');
  if (!/^\d{4}-\d{2}-\d{2}$/.test(hireDate) || hireDate.startsWith('0000') ||
      !Number.isFinite(parsedDate.getTime()) || parsedDate.toISOString().slice(0, 10) !== hireDate) {
    throw badInput('Enter a valid hire date.');
  }
  const supervisor = number('supervisor', 'Supervisor', 1);
  if (supervisor !== null && supervisor === id) throw badInput('An employee cannot supervise themselves.');
  return {
    name: field('name', 'Employee name', 150, true),
    role: field('role', 'Job role', 50, true),
    department: field('department', 'Department', 100, true),
    status, hireDate, supervisor,
    capacity: number('capacity', 'Workload capacity', 0, 9999999999),
    contact: field('contact', 'Contact information', 500),
    responsibilities: field('responsibilities', 'Responsibilities', 4000),
    accessLevel: field('accessLevel', 'Access level', 50)
  };
}

export async function listStaff(connection) {
  const { rows } = await connection.execute(`
    SELECT s.staff_id AS id, s.employee_name AS name, s.department, s.job_role AS role,
           s.employment_status AS status, TO_CHAR(s.hire_date, 'YYYY-MM-DD') AS hire_date,
           s.supervisor_reference AS supervisor_id, m.employee_name AS supervisor,
           s.workload_capacity AS capacity, s.contact_information AS contact,
           s.assigned_responsibilities AS responsibilities, s.employee_access_level AS access_level
    FROM hms_staff s LEFT JOIN hms_staff m ON m.staff_id = s.supervisor_reference
    ORDER BY s.department, s.employee_name, s.staff_id`, {}, { outFormat: oracledb.OUT_FORMAT_OBJECT });
  return { staff: rows };
}

export async function createStaff(connection, body) {
  const fields = staffFields(body);
  try {
    const result = await connection.execute(`
      INSERT INTO hms_staff (employee_name, job_role, department, employment_status, hire_date,
        supervisor_reference, workload_capacity, contact_information, assigned_responsibilities, employee_access_level)
      VALUES (:name, :role, :department, :status, TO_DATE(:hireDate, 'YYYY-MM-DD'), :supervisor,
        :capacity, :contact, :responsibilities, :accessLevel)
      RETURNING staff_id INTO :createdId`, {
      ...fields, createdId: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
    });
    await connection.commit();
    return { id: result.outBinds.createdId[0] };
  } catch (error) {
    if (error.errorNum === 2291) throw badInput('The selected supervisor no longer exists.');
    throw error;
  }
}

export async function updateStaff(connection, id, body) {
  const fields = staffFields(body, id);
  try {
    const result = await connection.execute(`
      UPDATE hms_staff SET employee_name = :name, job_role = :role, department = :department,
        employment_status = :status,
        hire_date = CASE WHEN TRUNC(hire_date) = TO_DATE(:hireDate, 'YYYY-MM-DD') THEN hire_date
                         ELSE TO_DATE(:hireDate, 'YYYY-MM-DD') END,
        supervisor_reference = :supervisor, workload_capacity = :capacity, contact_information = :contact,
        assigned_responsibilities = :responsibilities, employee_access_level = :accessLevel
      WHERE staff_id = :id`, { ...fields, id });
    if (!result.rowsAffected) throw Object.assign(new Error('This employee no longer exists.'), { status: 404 });
    await connection.commit();
    return { id };
  } catch (error) {
    if (error.errorNum === 2291) throw badInput('The selected supervisor no longer exists.');
    throw error;
  }
}

export async function deleteStaff(connection, id) {
  try {
    const result = await connection.execute('DELETE FROM hms_staff WHERE staff_id = :id', { id });
    if (!result.rowsAffected) throw Object.assign(new Error('This employee no longer exists.'), { status: 404 });
    await connection.commit();
    return { id };
  } catch (error) {
    if (error.errorNum === 2292) {
      throw Object.assign(new Error('This employee is referenced by other records, such as supervisor assignments, housekeeping tasks, or audit logs. You can mark the employee Inactive instead.'), { status: 409 });
    }
    throw error;
  }
}
