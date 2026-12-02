import { mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { createApp } from './app.js';
import { createDatabase } from './database.js';

const port = Number(process.env.API_PORT ?? 3000);
const host = process.env.API_HOST ?? '127.0.0.1';
const defaultDatabasePath = fileURLToPath(
  new URL('../data/activities.sqlite', import.meta.url),
);
const databasePath = resolve(process.env.API_DB_PATH ?? defaultDatabasePath);

if (!Number.isInteger(port) || port < 1 || port > 65535) {
  throw new RangeError('API_PORT must be an integer between 1 and 65535.');
}

mkdirSync(dirname(databasePath), { recursive: true });
const database = createDatabase(databasePath);
const server = createApp({ database }).listen(port, host, () => {
  console.log(`Activity API listening on http://${host}:${port}`);
});

function shutdown() {
  server.close(() => {
    database.close();
  });
}

process.once('SIGINT', shutdown);
process.once('SIGTERM', shutdown);
