import { randomUUID } from 'node:crypto';
import express from 'express';

const apiPrefix = '/api/v1';
const maxSyncBatchSize = 100;

class HttpError extends Error {
  constructor(status, code) {
    super(code);
    this.status = status;
    this.code = code;
  }
}

export function createApp({ database }) {
  const app = express();
  app.disable('x-powered-by');
  app.use(express.json({ limit: '64kb' }));

  app.get('/api/health', (_request, response) => {
    response.json({ status: 'ok' });
  });

  app.get(`${apiPrefix}/activities/stats`, (_request, response) => {
    const total = database
      .prepare('SELECT COUNT(*) AS total FROM activities')
      .get().total;
    const rows = database
      .prepare(
        'SELECT type, COUNT(*) AS count FROM activities GROUP BY type ORDER BY type COLLATE NOCASE',
      )
      .all();

    response.json({
      total,
      byType: Object.fromEntries(rows.map((row) => [row.type, row.count])),
    });
  });

  app.post(`${apiPrefix}/activities/sync`, (request, response) => {
    const activities = request.body?.activities;
    if (!Array.isArray(activities) || activities.length > maxSyncBatchSize) {
      throw new HttpError(400, 'invalid_sync_batch');
    }

    const records = activities.map((activity) =>
      parseActivity(activity, { requireClientId: true }),
    );
    const upsert = database.prepare(`
      INSERT INTO activities (client_id, type, description, created_at)
      VALUES (?, ?, ?, ?)
      ON CONFLICT(client_id) DO NOTHING
    `);
    const selectByClientId = database.prepare(
      'SELECT * FROM activities WHERE client_id = ?',
    );

    database.exec('BEGIN IMMEDIATE');
    try {
      const saved = records.map((record) => {
        upsert.run(
          record.clientId,
          record.type,
          record.description,
          record.createdAt,
        );
        return toActivity(selectByClientId.get(record.clientId));
      });
      database.exec('COMMIT');
      response.json({ synced: saved.length, activities: saved });
    } catch (error) {
      database.exec('ROLLBACK');
      throw error;
    }
  });

  app.get(`${apiPrefix}/activities`, (request, response) => {
    const limit = parseLimit(request.query.limit);
    const rows = database
      .prepare(
        'SELECT * FROM activities ORDER BY created_at DESC, id DESC LIMIT ?',
      )
      .all(limit);
    response.json({ activities: rows.map(toActivity) });
  });

  app.post(`${apiPrefix}/activities`, (request, response) => {
    const record = parseActivity(request.body, { requireClientId: false });
    const existing = database
      .prepare('SELECT * FROM activities WHERE client_id = ?')
      .get(record.clientId);
    if (existing) {
      response.status(200).json({ activity: toActivity(existing) });
      return;
    }

    const result = database
      .prepare(
        'INSERT INTO activities (client_id, type, description, created_at) VALUES (?, ?, ?, ?)',
      )
      .run(
        record.clientId,
        record.type,
        record.description,
        record.createdAt,
      );
    const saved = database
      .prepare('SELECT * FROM activities WHERE id = ?')
      .get(Number(result.lastInsertRowid));
    response.status(201).json({ activity: toActivity(saved) });
  });

  app.get(`${apiPrefix}/activities/:id`, (request, response) => {
    const id = parseId(request.params.id);
    const row = database
      .prepare('SELECT * FROM activities WHERE id = ?')
      .get(id);
    if (!row) {
      throw new HttpError(404, 'activity_not_found');
    }
    response.json({ activity: toActivity(row) });
  });

  app.put(`${apiPrefix}/activities/:id`, (request, response) => {
    const id = parseId(request.params.id);
    const record = parseActivity(request.body, { requireClientId: false });
    const result = database
      .prepare(
        'UPDATE activities SET type = ?, description = ?, created_at = ? WHERE id = ?',
      )
      .run(record.type, record.description, record.createdAt, id);
    if (result.changes === 0) {
      throw new HttpError(404, 'activity_not_found');
    }

    const updated = database
      .prepare('SELECT * FROM activities WHERE id = ?')
      .get(id);
    response.json({ activity: toActivity(updated) });
  });

  app.delete(`${apiPrefix}/activities/:id`, (request, response) => {
    const id = parseId(request.params.id);
    const result = database
      .prepare('DELETE FROM activities WHERE id = ?')
      .run(id);
    if (result.changes === 0) {
      throw new HttpError(404, 'activity_not_found');
    }
    response.status(204).end();
  });

  app.use(apiPrefix, (_request, response) => {
    response.status(404).json({ error: 'route_not_found' });
  });

  app.use((error, _request, response, next) => {
    if (response.headersSent) {
      next(error);
      return;
    }

    if (error instanceof HttpError) {
      response.status(error.status).json({ error: error.code });
      return;
    }
    if (error?.type === 'entity.parse.failed') {
      response.status(400).json({ error: 'invalid_json' });
      return;
    }

    console.error('Unhandled API error:', error);
    response.status(500).json({ error: 'internal_server_error' });
  });

  return app;
}

function parseActivity(value, { requireClientId = true } = {}) {
  if (value == null || typeof value !== 'object' || Array.isArray(value)) {
    throw new HttpError(400, 'invalid_activity');
  }

  const type = parseText(value.type, 40, 'invalid_type');
  const description = parseText(value.description, 180, 'invalid_description');
  const parsedDate = new Date(value.createdAt);
  if (
    typeof value.createdAt !== 'string' ||
    !Number.isFinite(parsedDate.getTime())
  ) {
    throw new HttpError(400, 'invalid_created_at');
  }

  const suppliedClientId = value.clientId;
  if (
    requireClientId &&
    (typeof suppliedClientId !== 'string' || suppliedClientId.trim().length === 0)
  ) {
    throw new HttpError(400, 'invalid_client_id');
  }
  if (
    suppliedClientId != null &&
    (typeof suppliedClientId !== 'string' ||
      suppliedClientId.trim().length > 128 ||
      suppliedClientId.trim().length === 0)
  ) {
    throw new HttpError(400, 'invalid_client_id');
  }

  return {
    clientId: suppliedClientId?.trim() || randomUUID(),
    type,
    description,
    createdAt: parsedDate.toISOString(),
  };
}

function parseText(value, maxLength, errorCode) {
  if (
    typeof value !== 'string' ||
    value.trim().length === 0 ||
    value.trim().length > maxLength
  ) {
    throw new HttpError(400, errorCode);
  }
  return value.trim();
}

function parseLimit(value) {
  if (value == null) return 100;
  if (typeof value !== 'string' || !/^\d+$/.test(value)) {
    throw new HttpError(400, 'invalid_limit');
  }
  const limit = Number(value);
  if (!Number.isSafeInteger(limit) || limit < 1 || limit > 200) {
    throw new HttpError(400, 'invalid_limit');
  }
  return limit;
}

function parseId(value) {
  if (!/^[1-9]\d*$/.test(value)) {
    throw new HttpError(400, 'invalid_id');
  }
  const id = Number(value);
  if (!Number.isSafeInteger(id)) {
    throw new HttpError(400, 'invalid_id');
  }
  return id;
}

function toActivity(row) {
  return {
    id: Number(row.id),
    clientId: row.client_id,
    type: row.type,
    description: row.description,
    createdAt: row.created_at,
    isSynced: true,
  };
}
