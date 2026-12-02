# Local activity API

This development API uses Node.js, Express, and SQLite. It provides activity
CRUD, idempotent batch sync, and server-side activity counts. Node.js 22.13 or
newer is required for the built-in `node:sqlite` module.

## Run locally

From PowerShell:

```powershell
Set-Location backend
npm.cmd install
$env:API_HOST = "0.0.0.0"
npm.cmd start
```

The server listens on port `3000` by default and stores data in
`backend/data/activities.sqlite`. `API_HOST`, `API_PORT`, and `API_DB_PATH` can
override the bind address, port, and database path. The default bind address is
`127.0.0.1`; use `0.0.0.0` only when the Android device must reach the server
over the same private Wi-Fi network.

Find the PC's private IPv4 address with `ipconfig`, then launch Flutter from the
repository root:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.25:3000/api/v1
```

Replace the example address with the PC's Wi-Fi IPv4 address. The Flutter
client permits private-network HTTP only in debug builds; release builds must
use HTTPS.

## Endpoints

- `GET /api/health`
- `GET /api/v1/activities?limit=100`
- `GET /api/v1/activities/:id`
- `POST /api/v1/activities`
- `PUT /api/v1/activities/:id`
- `DELETE /api/v1/activities/:id`
- `POST /api/v1/activities/sync`
- `GET /api/v1/activities/stats`

Activity JSON uses `type`, `description`, and ISO-8601 `createdAt`. Sync batches
contain up to 100 activities and require a stable `clientId`; repeating a batch
with the same IDs does not create duplicates. The Flutter report screen sends
pending local activities with this endpoint and shows the server's aggregate
counts when connected.

## Security boundary

Authentication is not included in this MVP. Keep the service on a trusted
private network and do not expose it to the public Internet. Anyone who can
reach it can read, create, update, and delete activity records. The API binds
to loopback by default; binding to `0.0.0.0` exposes it on every network
interface.

Run the API test suite with:

```powershell
npm.cmd test
```
