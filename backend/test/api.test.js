import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { afterEach, beforeEach, test } from 'node:test';

import { createApp } from '../src/app.js';
import { createDatabase } from '../src/database.js';

let database;
let server;
let baseUrl;

beforeEach(async () => {
  database = createDatabase(':memory:');
  server = createServer(createApp({ database }));
  await new Promise((resolve, reject) => {
    server.once('error', reject);
    server.listen(0, '127.0.0.1', resolve);
  });
  const address = server.address();
  baseUrl = `http://127.0.0.1:${address.port}`;
});

afterEach(async () => {
  await new Promise((resolve, reject) => {
    server.close((error) => (error ? reject(error) : resolve()));
  });
  database.close();
});

test('health endpoint responds without exposing database details', async () => {
  const response = await fetch(`${baseUrl}/api/health`);

  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { status: 'ok' });
});

test('creates, reads, updates, and deletes an activity', async () => {
  const created = await request('/api/v1/activities', 'POST', {
    clientId: 'device-1:activity-1',
    type: 'Sensor',
    description: 'Shake detected',
    createdAt: '2026-12-02T10:00:00.000Z',
  });
  assert.equal(created.response.status, 201);
  assert.equal(created.body.activity.description, 'Shake detected');

  const id = created.body.activity.id;
  const read = await request(`/api/v1/activities/${id}`);
  assert.equal(read.response.status, 200);
  assert.equal(read.body.activity.clientId, 'device-1:activity-1');

  const updated = await request(`/api/v1/activities/${id}`, 'PUT', {
    type: 'Eco',
    description: 'Updated record',
    createdAt: '2026-12-02T10:05:00.000Z',
  });
  assert.equal(updated.response.status, 200);
  assert.equal(updated.body.activity.description, 'Updated record');

  const deleted = await fetch(`${baseUrl}/api/v1/activities/${id}`, {
    method: 'DELETE',
  });
  assert.equal(deleted.status, 204);
  assert.equal(
    (await fetch(`${baseUrl}/api/v1/activities/${id}`)).status,
    404,
  );
});

test('rejects invalid activity data and invalid limits', async () => {
  const invalidActivity = await request('/api/v1/activities', 'POST', {
    type: ' ',
    description: 'Missing required type',
    createdAt: 'not-a-date',
  });
  assert.equal(invalidActivity.response.status, 400);
  assert.deepEqual(invalidActivity.body, { error: 'invalid_type' });

  const invalidLimit = await fetch(`${baseUrl}/api/v1/activities?limit=201`);
  assert.equal(invalidLimit.status, 400);
  assert.deepEqual(await invalidLimit.json(), { error: 'invalid_limit' });
});

test('sync is idempotent for a client activity key and returns grouped stats', async () => {
  const payload = {
    activities: [
      {
        clientId: 'phone-a:42',
        type: 'Sensor',
        description: 'Shake detected',
        createdAt: '2026-12-02T10:00:00.000Z',
      },
    ],
  };

  const firstSync = await request('/api/v1/activities/sync', 'POST', payload);
  const secondSync = await request('/api/v1/activities/sync', 'POST', payload);
  assert.equal(firstSync.response.status, 200);
  assert.equal(secondSync.body.synced, 1);
  assert.equal(firstSync.body.activities[0].id, secondSync.body.activities[0].id);

  const stats = await fetch(`${baseUrl}/api/v1/activities/stats`);
  assert.deepEqual(await stats.json(), {
    total: 1,
    byType: { Sensor: 1 },
  });
});

test('returns activities in newest-first order', async () => {
  await request('/api/v1/activities', 'POST', {
    clientId: 'device-a:first',
    type: 'Eco',
    description: 'First',
    createdAt: '2026-12-01T10:00:00.000Z',
  });
  await request('/api/v1/activities', 'POST', {
    clientId: 'device-a:second',
    type: 'Route',
    description: 'Second',
    createdAt: '2026-12-02T10:00:00.000Z',
  });

  const response = await fetch(`${baseUrl}/api/v1/activities?limit=1`);
  const body = await response.json();

  assert.equal(response.status, 200);
  assert.deepEqual(body.activities.map((activity) => activity.description), [
    'Second',
  ]);
});

async function request(path, method = 'GET', body) {
  const response = await fetch(`${baseUrl}${path}`, {
    method,
    headers: body == null ? undefined : { 'Content-Type': 'application/json' },
    body: body == null ? undefined : JSON.stringify(body),
  });
  return {
    response,
    body: response.status === 204 ? null : await response.json(),
  };
}
