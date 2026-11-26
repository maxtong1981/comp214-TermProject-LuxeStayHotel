const currentPath = location.pathname.replace(/\/$/, '');
const operationsPage = currentPath === '/operations';
const staffPage = currentPath === '/staff';
const pageTitle = staffPage ? 'Staff directory' : operationsPage ? 'Room operations' : 'Reservations';
const title = document.querySelector('#title');
const description = document.querySelector('#description');
const content = document.querySelector('#content');
const connection = document.querySelector('#connection');
const pageStatus = document.querySelector('#page-status');
const reload = document.querySelector('#reload');

document.title = pageTitle + ' | LuxeStay';
title.textContent = pageTitle;
description.textContent = staffPage
  ? 'Manage employee records, roles, and reporting assignments.'
  : operationsPage
  ? 'Track room readiness, housekeeping shifts, and audit activity.'
  : 'Review guest stays, room assignments, and payment history.';
document.querySelector(staffPage ? '#staff-link' : operationsPage ? '#operations-link' : '#bookings-link')
  .setAttribute('aria-current', 'page');

function element(tag, value, className) {
  const node = document.createElement(tag);
  if (value !== undefined) node.textContent = value;
  if (className) node.className = className;
  return node;
}

function message(node, value, kind = 'info') {
  node.replaceChildren();
  if (value) node.append(element('div', value, 'message ' + kind));
}

async function api(route, body, method = 'POST') {
  const options = body === undefined ? undefined : {
    method, headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body)
  };
  const response = await fetch('/api' + route, options);
  const result = await response.json();
  if (!response.ok) throw new Error(result.error);
  return result;
}

function button(label, callback, className = 'secondary') {
  const node = element('button', label, className);
  node.type = 'button';
  node.addEventListener('click', async () => {
    node.disabled = true;
    try {
      await callback();
    } finally {
      node.disabled = false;
    }
  });
  return node;
}

function panel(label, detail) {
  const section = element('section', undefined, 'panel');
  const heading = element('header', undefined, 'panel-heading');
  heading.append(element('h2', label));
  if (detail) heading.append(element('p', detail));
  section.append(heading);
  return section;
}

function metrics(items) {
  const group = element('dl', undefined, 'metrics');
  for (const [label, value] of items) {
    const metric = element('div', undefined, 'metric');
    metric.append(element('dt', label), element('dd', value));
    group.append(metric);
  }
  return group;
}

const currency = new Intl.NumberFormat('en-CA', { style: 'currency', currency: 'CAD' });
const money = value => value == null ? '—' : currency.format(value);
const status = value => value == null ? '—' : element('span', value, 'pill ' + value.toLowerCase().replaceAll(' ', '-'));

function table(rows, columns, label) {
  if (!rows.length) return element('p', 'No records to display.', 'empty');
  const wrapper = element('div', undefined, 'table-wrap');
  wrapper.tabIndex = 0;
  wrapper.setAttribute('role', 'region');
  wrapper.setAttribute('aria-label', label);
  const grid = element('table');
  const header = grid.createTHead().insertRow();
  for (const [heading] of columns) {
    const cell = element('th', heading);
    cell.scope = 'col';
    header.append(cell);
  }
  const body = grid.createTBody();
  for (const row of rows) {
    const record = body.insertRow();
    for (const [, key, formatter] of columns) {
      const value = formatter ? formatter(row[key], row) : row[key];
      record.insertCell().append(value ?? '—');
    }
  }
  wrapper.append(grid);
  return wrapper;
}

function selectField(label, options, value) {
  const field = element('label', undefined, 'field');
  const select = element('select');
  field.append(element('span', label), select);
  for (const [id, text] of options) select.add(new Option(text, id));
  if (value != null) select.value = value;
  return { field, select };
}

let selectedReservation;

function renderBookings({ reservations, pricing, guests }) {
  content.append(metrics([
    ['Reservations', reservations.length],
    ['Distinct guests', new Set(reservations.map(row => row.GUEST_ID)).size],
    ['Room types', new Set(pricing.map(row => row.ROOM_TYPE)).size]
  ]));

  const workspace = element('div', undefined, 'workspace');
  const list = panel('Reservation register', 'Select a stay to view its rooms and payments.');
  const detail = panel('Reservation details');
  const filter = element('input');
  filter.type = 'search';
  filter.placeholder = 'Search name or reservation ID';
  filter.setAttribute('aria-label', filter.placeholder);
  filter.className = 'search';
  const results = element('div');
  const full = element('div');
  detail.append(full);
  let request = 0;

  async function openReservation(row, confirmation) {
    selectedReservation = row.ID;
    drawRows();
    const current = ++request;
    message(full, 'Loading reservation #' + row.ID + '…');
    try {
      const data = await api('/reservations/' + row.ID);
      if (current !== request) return;
      renderStay(full, row, data, value => {
        if (current === request) return openReservation(row, value);
      }, confirmation);
    } catch (error) {
      if (current === request) message(full, error.message, 'error');
    }
  }

  function drawRows() {
    const term = filter.value.trim().toLowerCase();
    const rows = reservations.filter(row => (row.ID + ' ' + row.GUEST).toLowerCase().includes(term));
    results.replaceChildren(table(rows, [
      ['Guest', 'GUEST', (name, row) => {
        const node = button(name, () => openReservation(row), 'record-link');
        node.setAttribute('aria-pressed', String(row.ID === selectedReservation));
        return node;
      }],
      ['Stay ID', 'ID', id => '#' + id], ['Check-in', 'CHECK_IN'], ['Status', 'STATUS', status]
    ], 'Reservation register'));
  }

  filter.addEventListener('input', drawRows);
  const tools = element('div', undefined, 'directory-tools');
  const add = button('New reservation', () => reservationEditor(guests), 'primary');
  add.disabled = !guests.length;
  tools.append(filter, add);
  list.append(tools, results);
  workspace.append(list, detail);
  content.append(workspace);

  const rates = panel('Room types & seasonal rates');
  rates.append(table(pricing, [
    ['Room type', 'ROOM_TYPE'], ['Season', 'SEASON'], ['Dates', 'PERIOD'],
    ['Nightly rate', 'RATE', money], ['Min. nights', 'MINIMUM_STAY'], ['Status', 'STATUS', status]
  ], 'Room types and seasonal rates'));
  content.append(rates);

  const initial = reservations.find(row => row.ID === selectedReservation) ?? reservations[0];
  if (initial) openReservation(initial);
  else message(full, 'No reservation is available.');
  drawRows();
}


function reservationEditor(guests) {
  let quote;
  function requestedDates(values) {
    return { checkIn: values.get('checkIn'), checkOut: values.get('checkOut') };
  }
  recordModal('New reservation', 'Save reservation', async values => {
    const dates = requestedDates(values);
    const roomId = Number(values.get('roomId'));
    const room = quote?.rooms.find(row => row.ID === roomId);
    if (!room || quote.checkIn !== dates.checkIn || quote.checkOut !== dates.checkOut) {
      throw new Error('Check availability for the selected dates and choose a room.');
    }
    const result = await api('/reservations', {
      ...dates, guestId: Number(values.get('guestId')), roomId, quotedTotalCents: room.totalCents
    });
    selectedReservation = result.id;
    return 'Reservation #' + result.id + ' saved with room ' + room.ROOM + '.';
  }, form => {
    const fields = element('div', undefined, 'editor-fields');
    const guest = selectField('Guest', [['', 'Choose a guest'], ...guests.map(row =>
      [row.ID, row.NAME + ' · ' + row.MEMBERSHIP + ' · #' + row.ID]
    )]);
    guest.select.name = 'guestId';
    guest.select.required = true;
    guest.field.classList.add('full');
    fields.append(guest.field);

    function dateField(label, name) {
      const field = element('label', undefined, 'field');
      const input = element('input');
      input.type = 'date';
      input.name = name;
      input.required = true;
      field.append(element('span', label), input);
      fields.append(field);
      return input;
    }
    const checkIn = dateField('Check-in', 'checkIn');
    const checkOut = dateField('Check-out', 'checkOut');
    const room = selectField('Available room', [['', 'Check availability first']]);
    room.select.name = 'roomId';
    room.select.required = true;
    room.field.classList.add('full');

    const availability = element('div');
    availability.setAttribute('role', 'status');
    const resetQuote = () => {
      quote = undefined;
      room.select.replaceChildren(new Option('Check availability first', ''));
      message(availability, '');
    };
    checkIn.addEventListener('input', resetQuote);
    checkOut.addEventListener('input', resetQuote);
    room.select.addEventListener('change', () => {
      const selected = quote?.rooms.find(row => row.ID === Number(room.select.value));
      if (selected) {
        message(availability, money(selected.NIGHTLY_RATE) + ' per night × ' + quote.nights +
          (quote.nights === 1 ? ' night = ' : ' nights = ') + money(selected.totalCents / 100), 'success');
      } else message(availability, '');
    });
    const check = button('Check availability', async () => {
      resetQuote();
      const dates = { checkIn: checkIn.value, checkOut: checkOut.value };
      if (!dates.checkIn || !dates.checkOut || dates.checkOut <= dates.checkIn) {
        message(availability, 'Choose check-in and a later check-out date.', 'error');
        return;
      }
      message(availability, 'Checking available rooms…');
      const datesStillMatch = () => checkIn.value === dates.checkIn && checkOut.value === dates.checkOut;
      try {
        const result = await api('/rooms/availability?' + new URLSearchParams(dates));
        if (!datesStillMatch()) return;
        quote = { ...result, ...dates };
        room.select.replaceChildren(new Option(result.rooms.length ? 'Choose an available room' : 'No rooms available', ''));
        for (const row of result.rooms) {
          room.select.add(new Option(row.ROOM + ' · ' + row.ROOM_TYPE + ' · ' +
            row.CAPACITY + ' guests · ' + money(row.totalCents / 100), row.ID));
        }
        message(availability, result.rooms.length ? result.rooms.length + ' available room(s).' : 'No rooms available for these dates.');
      } catch (error) {
        if (datesStillMatch()) message(availability, error.message, 'error');
      }
    });
    const controls = element('div', undefined, 'full');
    controls.append(check);
    fields.append(controls, room.field);
    form.append(fields, element('p', 'Quotes use the selected room’s base nightly rate.', 'editor-help'), availability);
  });
}

function renderStay(container, row, data, refresh, confirmation) {
  const summary = element('div', undefined, 'stay-summary');
  summary.append(
    element('strong', row.GUEST + ' · #' + row.ID),
    element('span', row.CHECK_IN + ' to ' + row.CHECK_OUT),
    element('span', row.MEMBERSHIP + ' member · ' + row.POINTS + ' points · ' + money(row.TOTAL))
  );
  const roomsHeading = element('h3', 'Room assignments');
  const roomTable = table(data.allocations, [
    ['Room', 'ROOM'], ['Type', 'ROOM_TYPE'], ['From', 'STARTS'], ['To', 'ENDS'], ['Status', 'STATUS', status]
  ], 'Room assignments');
  const paymentsHeading = element('h3', 'Payments');
  const count = element('p', 'hms_operations.list_res_payments returned ' + data.paymentCount + '.', 'routine');
  const paymentTable = table(data.payments, [
    ['ID', 'ID'], ['Type', 'KIND'], ['Amount', 'AMOUNT', money], ['Status', 'STATUS', status],
    ['Reference', 'REFERENCE'], ['Balance', 'BALANCE', money]
  ], 'Reservation payments');
  container.replaceChildren(summary, roomsHeading, roomTable, paymentsHeading, count, paymentTable);
  if (!data.payments.length) return;
  const available = data.payments.find(payment => payment.STATUS === 'Completed' && !payment.REFERENCE);
  const { field, select } = selectField('Payment', data.payments.map(p => [p.ID, '#' + p.ID + ' · ' + p.KIND]), available?.ID);
  const controls = element('div', undefined, 'controls');
  const feedback = element('div');
  feedback.setAttribute('role', 'status');
  if (confirmation) message(feedback, confirmation, 'success');
  const state = button('Check status', async () => {
    message(feedback, 'Checking payment…');
    try {
      const response = await api('/payments/' + select.value + '/state');
      message(feedback, 'hms_operations.payment_state returned ' + response.value + '.', 'success');
    } catch (error) {
      message(feedback, error.message, 'error');
    }
  });
  const assign = button('Assign reference', async () => {
    message(feedback, 'Assigning reference…');
    try {
      const response = await api('/payments/' + select.value + '/reference', {});
      await refresh('hms_operations.assign_payment_ref saved ' + response.value + '.');
    } catch (error) {
      message(feedback, error.message, 'error');
    }
  }, 'primary');
  controls.append(field, state, assign);
  container.append(controls, feedback);
}

function renderOperations({ rooms, housekeeping, staff, audit }) {
  content.append(metrics([
    ['Rooms', rooms.length],
    ['Ready rooms', rooms.filter(room => room.READINESS === 'Ready').length],
    ['Open cleaning tasks', housekeeping.filter(task => task.CLEANING !== 'Completed').length]
  ]));
  const workspace = element('div', undefined, 'workspace');
  const inventory = panel('Room inventory');
  const roomColumns = [
    ['Room', 'ROOM'], ['Type', 'ROOM_TYPE'], ['Capacity', 'CAPACITY'],
    ['Status', 'STATUS', status], ['Readiness', 'READINESS', status]
  ];
  let inventoryTable = table(rooms, roomColumns, 'Room inventory');
  inventory.append(inventoryTable);
  const log = panel('Audit log', 'Most recent saved activity.');
  let savedAudit = auditTable(audit);
  log.append(savedAudit);
  const actions = panel('Room inspection');
  if (rooms.length) {
    const room = selectField('Room', rooms.map(row => [row.ID, row.ROOM + ' · ' + row.ROOM_TYPE]));
    const values = ['Clean', 'Occupied', 'Maintenance', 'Unavailable'];
    const operationalStatus = selectField('New operational status', []);
    const selectedRoom = () => rooms.find(row => row.ID === Number(room.select.value));
    function updateStatus() {
      const currentStatus = selectedRoom().STATUS;
      operationalStatus.select.replaceChildren(new Option('Choose a new status', ''));
      for (const value of values) {
        if (value !== currentStatus) operationalStatus.select.add(new Option(value, value));
      }
    }
    room.select.addEventListener('change', updateStatus);
    updateStatus();

    const countResult = element('div');
    countResult.setAttribute('role', 'status');
    const countAction = element('div', undefined, 'inspection-action');
    countAction.append(
      button('Count stays', async () => {
        const selected = selectedRoom();
        message(countResult, 'Counting allocations…');
        try {
          const result = await api('/rooms/' + selected.ID + '/stays');
          message(countResult, 'Room ' + selected.ROOM + ' has ' + result.value + ' non-cancelled allocation records.', 'success');
        } catch (error) {
          message(countResult, error.message, 'error');
        }
      }),
      element('p', 'Calls the PL/SQL function HMS_OPERATIONS.ROOM_STAY_COUNT to count non-cancelled room allocations, including past stays. This only reads data.'),
      countResult
    );

    const saveResult = element('div');
    saveResult.setAttribute('role', 'status');
    const saveAction = element('div', undefined, 'inspection-action');
    saveAction.append(
      operationalStatus.field,
      button('Save room status', async () => {
        const selected = selectedRoom();
        const newStatus = operationalStatus.select.value;
        if (!newStatus) {
          message(saveResult, 'Choose a new operational status.', 'error');
          operationalStatus.select.focus();
          return;
        }
        message(saveResult, 'Saving to Oracle…');
        try {
          const result = await api('/rooms/' + selected.ID + '/status', { status: newStatus }, 'PATCH');
          selected.STATUS = result.after;
          const updatedInventory = table(rooms, roomColumns, 'Room inventory');
          inventoryTable.replaceWith(updatedInventory);
          inventoryTable = updatedInventory;
          audit.unshift(result.audit);
          const updatedAudit = auditTable(audit.slice(0, 25));
          savedAudit.replaceWith(updatedAudit);
          savedAudit = updatedAudit;
          if (selectedRoom() === selected) updateStatus();
          message(saveResult, 'Room ' + selected.ROOM + ' saved: ' + result.before + ' → ' + result.after + '. Audit record #' + result.audit.ID + ' saved.', 'success');
        } catch (error) {
          message(saveResult, error.message, 'error');
        }
      }, 'primary'),
      element('p', 'Saves the new status in Oracle. The TRG_HMS_ROOMS_AUDIT trigger automatically records the old and new values in the Audit log.'),
      saveResult
    );
    actions.append(room.field, countAction, saveAction);
  } else actions.append(element('p', 'No rooms are available.', 'empty'));
  workspace.append(inventory, actions);
  content.append(workspace);

  const tasks = panel('Housekeeping & attendance');
  const tools = element('div', undefined, 'directory-tools');
  const add = button('New task', () => housekeepingEditor(rooms, staff), 'primary');
  add.disabled = !rooms.length;
  tools.append(add);
  tasks.append(tools, table(housekeeping, [
    ['Room', 'ROOM'], ['Assigned staff', 'STAFF'], ['Scheduled', 'SCHEDULE'], ['Shift', 'SHIFT'],
    ['Cleaning', 'CLEANING', status], ['Inspection', 'INSPECTION', status],
    ['Completed at', 'COMPLETED_AT'], ['Attendance', 'ATTENDANCE', status], ['Priority', 'PRIORITY', status],
    ['Actions', 'ID', (id, task) => {
      const edit = button('Edit', () => housekeepingEditor(rooms, staff, task));
      edit.setAttribute('aria-label', 'Edit task #' + id + ' for room ' + task.ROOM);
      return edit;
    }]
  ], 'Housekeeping and attendance'));
  content.append(tasks, log);
}


function housekeepingEditor(rooms, staff, task) {
  recordModal(task ? 'Edit housekeeping task' : 'New housekeeping task', task ? 'Save changes' : 'Create task',
    async values => {
      const payload = {
        staffId: values.get('staffId') ? Number(values.get('staffId')) : null,
        schedule: values.get('schedule'),
        priority: values.get('priority'),
        shift: values.get('shift') || null
      };
      if (task) {
        payload.cleaning = values.get('cleaning');
        payload.expectedCleaning = task.CLEANING;
        payload.inspection = payload.cleaning === 'Completed' ? values.get('inspection') || null : task.INSPECTION;
        await api('/housekeeping/' + task.ID, payload, 'PATCH');
        return 'Housekeeping task updated.';
      }
      payload.roomId = Number(values.get('roomId'));
      await api('/housekeeping', payload);
      return 'Housekeeping task created.';
    }, form => {
      const fields = element('div', undefined, 'editor-fields');
      const pick = (label, key, options, value) => {
        const control = selectField(label, options, value);
        control.select.name = key;
        fields.append(control.field);
        return control.select;
      };
      const choices = values => values.map(value => [value, value]);
      if (task) form.append(element('p', 'Room ' + task.ROOM + (task.COMPLETED_AT ? ' · Completed ' + task.COMPLETED_AT : '')));
      else {
        const room = pick('Room', 'roomId', [['', 'Choose a room'], ...rooms.map(row => [row.ID, row.ROOM + ' · ' + row.ROOM_TYPE])]);
        room.required = true;
      }
      const employees = staff.filter(row => row.STATUS === 'Active' || row.ID === task?.STAFF_ID);
      pick('Assigned employee', 'staffId', [['', 'Unassigned'], ...employees.map(row =>
        [row.ID, row.NAME + ' · ' + (row.STATUS === 'Inactive' ? 'Inactive' : row.ROLE)]
      )], task?.STAFF_ID);
      const schedule = element('input');
      schedule.type = 'datetime-local';
      schedule.name = 'schedule';
      schedule.required = true;
      schedule.value = task?.SCHEDULE.replace(' ', 'T') ?? '';
      const dateField = element('label', undefined, 'field');
      dateField.append(element('span', 'Scheduled time (Toronto)'), schedule);
      fields.append(dateField);
      pick('Priority', 'priority', choices(['Normal', 'High', 'Urgent']), task?.PRIORITY);
      pick('Shift', 'shift', [['', 'No shift'], ...choices(['Morning', 'Evening', 'Night'])], task?.SHIFT);
      if (task) {
        const next = { 'Pending': 'In Progress', 'In Progress': 'Completed' }[task.CLEANING];
        const cleaning = pick('Cleaning status', 'cleaning', choices(next ? [task.CLEANING, next] : [task.CLEANING]));
        const inspection = pick('Inspection result', 'inspection', [['', 'Not recorded'], ...choices(['Pending', 'Passed', 'Failed'])], task.INSPECTION ?? '');
        const help = element('p', 'Record an inspection result when cleaning is completed.', 'editor-help full');
        fields.append(help);
        function setInspectionAvailability() {
          inspection.disabled = cleaning.value !== 'Completed';
          help.hidden = !inspection.disabled;
        }
        cleaning.addEventListener('change', setInspectionAvailability);
        setInspectionAvailability();
      }
      form.append(fields);
    });
}

function auditTable(rows) {
  return table(rows, [
    ['ID', 'ID'], ['Entity', 'ENTITY'], ['Record', 'RECORD_ID'], ['Action', 'OPERATION', status],
    ['Recorded', 'RECORDED_AT'], ['Previous value', 'BEFORE_VALUE'], ['New value', 'AFTER_VALUE']
  ], 'Audit records');
}

async function loadPage(notice) {
  reload.disabled = true;
  message(pageStatus, 'Loading Oracle data…');
  try {
    const data = await api(staffPage ? '/staff' : operationsPage ? '/operations' : '/bookings');
    connection.textContent = 'Oracle connected';
    connection.dataset.state = 'connected';
    content.replaceChildren();
    if (staffPage) renderStaff(data);
    else if (operationsPage) renderOperations(data);
    else renderBookings(data);
    message(pageStatus, notice, 'success');
  } catch (error) {
    connection.textContent = 'Oracle unavailable';
    connection.dataset.state = 'error';
    message(pageStatus, error.message, 'error');
  } finally {
    reload.disabled = false;
  }
}


function renderStaff({ staff }) {
  content.append(metrics([
    ['Employees', staff.length],
    ['Active', staff.filter(employee => employee.STATUS === 'Active').length],
    ['Departments', new Set(staff.map(employee => employee.DEPARTMENT)).size]
  ]));
  const directory = panel('Employees');
  const tools = element('div', undefined, 'directory-tools');
  const search = element('input', undefined, 'search');
  search.type = 'search';
  search.placeholder = 'Search name, department, or role';
  search.setAttribute('aria-label', 'Search employees');
  tools.append(search, button('Add employee', () => staffEditor(staff), 'primary'));
  const results = element('div');
  function draw() {
    const term = search.value.trim().toLowerCase();
    results.replaceChildren(table(staff.filter(row =>
      [row.NAME, row.DEPARTMENT, row.ROLE].some(value => value.toLowerCase().includes(term))
    ), [
      ['Employee', 'NAME'], ['Department', 'DEPARTMENT'], ['Role', 'ROLE'],
      ['Status', 'STATUS', status], ['Hire date', 'HIRE_DATE'], ['Supervisor', 'SUPERVISOR'],
      ['Capacity', 'CAPACITY'],
      ['Actions', 'ID', (_, employee) => {
        const controls = element('div', undefined, 'staff-row-actions');
        const edit = button('Edit', () => staffEditor(staff, employee), 'secondary');
        const remove = button('Delete', () => confirmStaffDelete(employee), 'danger-outline');
        edit.setAttribute('aria-label', 'Edit ' + employee.NAME);
        remove.setAttribute('aria-label', 'Delete ' + employee.NAME);
        controls.append(edit, remove);
        return controls;
      }]
    ], 'Staff directory'));
  }
  search.addEventListener('input', draw);
  directory.append(tools, results);
  content.append(directory);
  draw();
}

const recordDialog = document.querySelector('#record-dialog');
recordDialog.addEventListener('cancel', event => {
  if (recordDialog.querySelector('form')?.inert) event.preventDefault();
});

function recordModal(titleText, label, submit, buildFields, destructive = false) {
  const heading = element('h2', titleText);
  heading.id = 'record-dialog-title';
  const form = element('form', undefined, 'record-form');
  const notice = element('div');
  notice.setAttribute('role', 'alert');
  const cancel = button('Cancel', () => recordDialog.close());
  const save = element('button', label, destructive ? 'danger' : 'primary');
  save.type = 'submit';
  const footer = element('div', undefined, 'record-dialog-footer');
  footer.append(cancel, save);
  buildFields(form);
  form.append(notice, footer);
  recordDialog.replaceChildren(heading, form);
  form.addEventListener('submit', async event => {
    event.preventDefault();
    if (form.inert) return;
    const values = new FormData(form);
    form.inert = true;
    message(notice, 'Saving to Oracle…');
    try {
      const result = await submit(values);
      recordDialog.close();
      await loadPage(result);
    } catch (error) {
      message(notice, error.message, 'error');
    } finally {
      form.inert = false;
      if (recordDialog.open) save.focus();
    }
  });
  recordDialog.showModal();
}

function staffEditor(staff, employee) {
  recordModal(employee ? 'Edit employee' : 'Add employee', employee ? 'Save changes' : 'Add employee',
    async values => {
      const payload = Object.fromEntries(values);
      for (const key of ['supervisor', 'capacity']) {
        payload[key] = payload[key] === '' ? null : Number(payload[key]);
      }
      await api(employee ? '/staff/' + employee.ID : '/staff', payload, employee ? 'PATCH' : 'POST');
      return employee ? 'Employee details updated.' : 'Employee added.';
    }, form => {
      const fields = element('div', undefined, 'editor-fields');
      function addField(label, key, property, options = {}) {
        const field = element('label', undefined, 'field');
        const input = element(options.multiline ? 'textarea' : 'input');
        input.name = key;
        if (!options.multiline) input.type = options.type || 'text';
        if (options.required) input.required = true;
        if (options.maxLength) input.maxLength = options.maxLength;
        if (options.type === 'number') {
          input.min = 0;
          input.max = 9999999999;
        }
        if (options.full) field.classList.add('full');
        input.value = employee?.[property] ?? '';
        field.append(element('span', label), input);
        fields.append(field);
      }
      const statusField = selectField('Employment status', [['Active', 'Active'], ['Inactive', 'Inactive']], employee?.STATUS);
      statusField.select.name = 'status';
      const supervisors = staff.filter(row => row.ID !== employee?.ID).map(row => [row.ID, row.NAME]);
      const supervisorField = selectField('Supervisor', [['', 'None'], ...supervisors], employee?.SUPERVISOR_ID);
      supervisorField.select.name = 'supervisor';

      addField('Employee name', 'name', 'NAME', { required: true, maxLength: 150, full: true });
      addField('Department', 'department', 'DEPARTMENT', { required: true, maxLength: 100 });
      addField('Job role', 'role', 'ROLE', { required: true, maxLength: 50 });
      fields.append(statusField.field);
      addField('Hire date', 'hireDate', 'HIRE_DATE', { required: true, type: 'date' });
      fields.append(supervisorField.field);
      addField('Workload capacity', 'capacity', 'CAPACITY', { type: 'number' });
      addField('Access level', 'accessLevel', 'ACCESS_LEVEL', { maxLength: 50 });
      addField('Contact information', 'contact', 'CONTACT', { maxLength: 500 });
      addField('Responsibilities', 'responsibilities', 'RESPONSIBILITIES', { maxLength: 4000, full: true, multiline: true });
      form.append(fields);
    });
}

function confirmStaffDelete(employee) {
  recordModal('Delete employee', 'Delete employee', async () => {
    await api('/staff/' + employee.ID, {}, 'DELETE');
    return 'Employee deleted.';
  }, form => {
    form.append(element('p', 'Permanently delete ' + employee.NAME + ' from the staff directory?'));
  }, true);
}

reload.addEventListener('click', () => loadPage());
loadPage();
