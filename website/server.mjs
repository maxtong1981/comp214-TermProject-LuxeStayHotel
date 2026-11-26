import express from 'express';
import oracledb from 'oracledb';
import { fileURLToPath } from 'node:url';
import { select, bookings, reservation, operations, checkout, countStays, saveRoomStatus } from './hotel.mjs';

import { availableRooms, createReservation } from './reservations.mjs';
import { createTask, updateTask } from './housekeeping.mjs';
import { listStaff, createStaff, updateStaff, deleteStaff } from './staff.mjs';

const app = express();
const port = Number(process.env.PORT || 3100);
const publicDir = fileURLToPath(new URL('./public/', import.meta.url));
const user = process.env.ORACLE_USER;
const password = process.env.ORACLE_PASSWORD;
const connectString = process.env.ORACLE_CONNECT_STRING;
let pool;

app.disable('x-powered-by');
app.use((req, res, next) => {
  if (!['127.0.0.1', 'localhost'].includes(req.hostname)) {
    return res.status(403).json({ error: 'Use the local demo address.' });
  }
  next();
});
app.use(express.json({ limit: '16kb' }));
app.use('/assets', express.static(publicDir, { index: false }));
app.get(['/', '/operations', '/staff'], (_req, res) => res.sendFile('index.html', { root: publicDir }));

function requestError(status, message) {
  return Object.assign(new Error(message), { status });
}

function positiveId(value) {
  const id = Number(value);
  if (!/^\d+$/.test(String(value)) || !Number.isSafeInteger(id) || id < 1) {
    throw requestError(400, 'Enter a positive whole number.');
  }
  return id;
}

async function database(action) {
  if (!user || !password || !connectString) {
    throw requestError(503, 'Oracle is not configured. Set the three ORACLE variables.');
  }
  pool ??= oracledb.createPool({
    user, password, connectString, poolMin: 0, poolMax: 3,
    queueTimeout: 10000, connectTimeout: 8, transportConnectTimeout: 5
  }).catch(error => {
    pool = undefined;
    throw error;
  });
  const connection = await (await pool).getConnection();
  try {
    connection.callTimeout = 8000;
    return await action(connection);
  } finally {
    await connection.close();
  }
}

function api(method, route, action, status = 200) {
  app[method]('/api' + route, async (req, res) => {
    res.set('Cache-Control', 'no-store');
    if (method !== 'get' && !req.is('application/json')) {
      throw requestError(415, 'Use a JSON request body.');
    }
    res.status(status).json(await database(connection => action(connection, req)));
  });
}

api('get', '/health', async connection => {
  await select(connection, 'SELECT 1 AS ok FROM dual');
  return { connected: true };
});
api('get', '/bookings', bookings);
api('get', '/rooms/availability', (connection, req) => availableRooms(connection, req.query.checkIn, req.query.checkOut));
api('post', '/reservations', (connection, req) => createReservation(connection, req.body), 201);
api('get', '/reservations/:id', (connection, req) => reservation(connection, positiveId(req.params.id)));
api('get', '/operations', operations);
api('post', '/housekeeping', (connection, req) => createTask(connection, req.body), 201);
api('patch', '/housekeeping/:id', (connection, req) => updateTask(connection, positiveId(req.params.id), req.body));
api('get', '/staff', listStaff);
api('post', '/staff', (connection, req) => createStaff(connection, req.body), 201);
api('patch', '/staff/:id', (connection, req) => updateStaff(connection, positiveId(req.params.id), req.body));
api('delete', '/staff/:id', (connection, req) => deleteStaff(connection, positiveId(req.params.id)));
api('get', '/rooms/:id/stays', (connection, req) => countStays(connection, positiveId(req.params.id)));
api('get', '/payments/:id/state', (connection, req) => checkout(connection, positiveId(req.params.id), false));
api('post', '/payments/:id/reference', (connection, req) => checkout(connection, positiveId(req.params.id), true));
api('patch', '/rooms/:id/status', (connection, req) => {
  const status = req.body?.status;
  if (!['Clean', 'Occupied', 'Maintenance', 'Unavailable'].includes(status)) {
    throw requestError(400, 'Choose a valid operational status.');
  }
  return saveRoomStatus(connection, positiveId(req.params.id), status);
});

app.use('/api', (_req, res) => res.status(404).json({ error: 'This action does not exist.' }));
app.use((error, _req, res, _next) => {
  if (error.errorNum >= 20000 && error.errorNum <= 20999) {
    return res.status(409).json({ error: error.message.split('\n')[0] });
  }
  if (error.status && error.status < 500) {
    const message = error.type === 'entity.parse.failed' ? 'Invalid request body.' : error.message;
    return res.status(error.status).json({ error: message });
  }
  if (error.status === 503) return res.status(503).json({ error: error.message });
  const code = error.code || 'Oracle error';
  console.error(code);
  res.status(503).json({ error: `The Oracle request could not complete (${code}).` });
});

app.listen(port, '127.0.0.1', () => {
  console.log(`LuxeStay Demo: http://127.0.0.1:${port}`);
});
