# Architecture and Requirements Audit

**Project inspected:** `actividad4-sensores-multimedia`
**Branch:** `delov`
**Audit date:** 2026-12-02
**Scope:** Initial read-only audit followed by P0 persistence and P1 API/report foundations. The current status below reflects code and tests after those changes.

## Scope and evidence

The repository does not contain the official "EcoTrack & RutaSegura Mobile" practice specification. Its README is still the default Flutter template and the app currently presents a product catalog and a sensor demo. Therefore, this audit maps the requirements explicitly listed in the request, not any unavailable rubric. Exact rubric mapping remains pending receipt of the official document.

Evidence inspected: `lib/main.dart`, `lib/presentation/views/catalogo_view.dart`, `lib/presentation/views/monitor_sensores_view.dart`, `lib/domain/`, `lib/data/`, `test/`, `pubspec.yaml`, Android release configuration, platform manifests, `README.md`, and tracked assets.

Status meanings:

- **COMPLETO:** the named capability is present in the existing demo scope.
- **PARCIAL:** some relevant foundation exists, but the stated requirement is not satisfied end to end.
- **NO IMPLEMENTADO:** no implementation was found.

## Requirements matrix

| Area / requirement | Status | Evidence and notes |
|---|---|---|
| `presentation` layer | PARCIAL | UI lives in `lib/presentation/views`; app entry point is in `lib/main.dart`. |
| `domain` layer and use cases | PARCIAL | Generic activity entity, stats value, and repository contract exist; rubric-specific use cases/entities remain undefined. |
| `data` layer and repository implementations | PARCIAL | SQLite database, DAO, and local repository exist for generic activity records; no remote data source. |
| Clean Architecture boundaries | PARCIAL | The activity persistence slice separates domain/data; the existing sensor/catalog UI is not yet integrated with it and still uses plugins in presentation. |
| Material Design 3 | COMPLETO (base) | `useMaterial3`, seeded `ColorScheme`, and shared card/app-bar themes are configured. |
| Responsive design | PARCIAL | Scrollable layouts and `Expanded` are used; there are no adaptive breakpoints, and product rows use fixed image dimensions. |
| Slivers | NO IMPLEMENTADO | No `CustomScrollView` or sliver widgets found. |
| `Wrap` | NO IMPLEMENTADO | Not used. |
| `GridView` | NO IMPLEMENTADO | Catalog is a vertical list. |
| Forms and form validation | PARCIAL | Activity entry form validates required description; EcoTrack/RutaSegura-specific forms remain unknown. |
| Loading, empty, and error states | COMPLETO (reports) | Reports provide loading, empty history, retryable error, and activity-save feedback states. |
| SQLite / `sqflite` dependency | COMPLETO (base) | `sqflite` is declared; versioned v1 database stores activity records locally. |
| DAO, tables, migrations | PARCIAL | DAO and schema exist; database creation/upgrade hooks are versioned, but no historical schema migration is yet required or tested. |
| Serialization (`toMap` / `fromMap`) | COMPLETO (activity record) | Entity stores UTC ISO-8601 timestamps and integer sync state. |
| Parameterized SQL / `whereArgs` | COMPLETO (current DAO) | ID filters use `whereArgs`; inserts use sqflite value binding; the aggregate query has fixed SQL and no external values. A malicious-looking description test remains stored as data. |
| Persistence across restart / offline-first | PARCIAL | Local repository writes records as pending, provides history/stats, and survives closing/reopening the DB. No app UI or remote sync flow consumes it yet; mobile hot restart was not device-tested. |
| HTTP REST client and JSON decoding | PARCIAL | Reusable `http` client decodes JSON and handles response statuses; no backend URL, endpoint schema, or feature-specific remote data source exists. |
| JWT and `Authorization: Bearer` | PARCIAL | Secure access-token storage and Bearer header attachment exist; login/refresh/token-issuance contract is unavailable. |
| API error handling and `rethrow` | PARCIAL | Client surfaces HTTP, network, timeout, and malformed-JSON failures; known API errors are rethrown, but no endpoint integration is verified. Sensor errors display; audio playback failures are still swallowed. |
| `sensors_plus` accelerometer stream | COMPLETO (demo) | `accelerometerEventStream()` updates X/Y/Z and detects threshold events. |
| Sensor subscription/resource cleanup | COMPLETO (demo) | Subscription and timer are cancelled and `AudioPlayer.dispose()` is called in `dispose()`. |
| `audioplayers` and bundled audio | COMPLETO (demo) | Dependency and `assets/audio/alerta_sacudida.mp3` are present and used. Playback errors are swallowed, so operational error reporting is incomplete. |
| Local notifications | NO IMPLEMENTADO | No plugin or notification flow found. |
| Workmanager/background work | NO IMPLEMENTADO | No plugin or worker registration found. |
| Reports and statistics | PARCIAL | Material 3 screen shows local totals, synced/pending counts, synchronization progress, and recent history; remote sync and rubric-specific metrics remain pending. |
| Unit tests | PARCIAL | Eleven unit tests cover serialization, DAO persistence/counts/SQL-looking input, pending writes, Bearer/JSON, HTTP/network failures, origin restriction, and invalid JSON; no real API/auth tests yet. |
| Widget tests | COMPLETO (minimum count) | Three passing widget tests cover catalog, sensor navigation, and registering/displaying a local activity. |
| Static analysis | COMPLETO | `dart analyze lib test` and standard `flutter analyze` passed with no issues. |
| Android release build | COMPLETO (build only) | `flutter build apk --release` succeeded and produced a 49.5 MB APK. The configured release signing uses the debug signing config, so this is not a production-ready release. |
| Secret scan | PARCIAL | A targeted scan of the current worktree found no matches for common API-key/token/private-key patterns. This is not a full historical Git scan or a guarantee of no secrets. |
| Official practice compliance | PARCIAL / UNVERIFIED | The official rubric was not present in the repository; the project README still says "A new Flutter project." |

## Architecture and implementation findings

### Existing modules

- **App shell and theme:** `MaterialApp`, a seeded Material 3 color scheme, and shared app-bar/card styling are present.
- **Catalog screen:** five fixed product entries with local images and a route to the sensor monitor.
- **Sensor screen:** live accelerometer values, shake threshold feedback, audio alert, manual playback button, and cleanup of owned resources.
- **Activity persistence slice:** generic `ActivityRecord` entity, versioned SQLite database, DAO, repository contract/implementation, local pending state, and aggregate counts. It is not yet wired to presentation or a network sync service.
- **Reports/API foundation:** report screen reads and writes through the domain repository; reusable HTTPS client decodes JSON, stores access tokens with `flutter_secure_storage`, and attaches Bearer headers. No real API endpoint is configured.
- **Assets:** product/header images and the shake-alert MP3 are declared in `pubspec.yaml`.

### Incomplete or missing modules

- The product does not currently implement EcoTrack or RutaSegura concepts from the requested practice title.
- Domain/data now exist only for generic activity persistence; rubric-specific EcoTrack/RutaSegura flows are still absent.
- Report entry/history uses a deliberately generic activity shape because the official schema is unavailable. Remote sync, login/refresh, and background work remain absent.
- The catalog's `onTap` is empty. The sensor view silently catches audio playback failures.
- Release signing is configured to use the debug key; do not distribute the generated APK as a signed production release.

## Validation results

| Check | Result |
|---|---|
| `dart analyze lib test` | Passed: no issues found. |
| `flutter analyze` | Passed: no issues found. |
| `flutter test` | Passed: 14 tests (11 unit, 3 widget). Includes persistence after DB close/reopen, SQL-looking text stored as data, Bearer/JSON/error handling, and local report entry. |
| `flutter build apk --release` | Passed: APK built at 49.5 MB. APK signing is still debug-configured. |
| Secret-pattern scan | No matches in the scanned current worktree; full commit history was not certified. |

## Prioritized closure plan

### P0 — Critical

1. Obtain and map the official practice rubric to acceptance criteria before finalizing EcoTrack/RutaSegura-specific records or API paths.
2. Extend the generic activity entity/schema/repository only as required by that rubric; SQLite v1/DAO/serialization and local report UI are in place.
3. Keep all filters parameterized and preserve the current invariant that user data is passed as values, never SQL text.
4. Wire local-first writes/history into real app flows and add remote sync only after the API contract is known.
5. Add migration tests when a schema version changes; current tests cover serialization, counts, SQL-looking data, and database reopen.

### P1 — Important

1. Connect the reusable REST client to documented API endpoints and domain-specific serialization.
2. Implement login/token refresh according to the official API; secure token storage and Bearer transport are already present.
3. Add remote sync/error/retry behavior consistent with the official API and offline requirements.
4. Refine the local report screen once official metrics and record types are known; local totals, status counts, history, and progress are present.
5. Add integration tests for real API/auth and device persistence; the minimum local unit/widget test count is met.

### P2 — Improvement / user experience

1. Refine Material 3 components, responsive layouts, typography, and consistent card patterns without moving business logic into UI.
2. Add explicit loading, empty, and recoverable error states; implement the screens/forms required by the official rubric.
3. Integrate sensor and audio flows with the application's actual records and user journeys; surface audio failures instead of silently ignoring them.
4. Add notifications and Workmanager only for documented background-use cases, with lifecycle and permission tests.
5. Replace debug release signing with managed production signing configuration and document reproducible release steps.

## Residual risks

- The official specification is unavailable, so requirement completeness cannot be certified.
- The current app is a sensor/multimedia catalog demo rather than a visible EcoTrack/RutaSegura implementation.
- Persistence and a generic local report flow are wired together, but still need the official record schema.
- Real API sync/login/refresh and background work remain open; the reusable REST/Bearer transport is not endpoint integration.
- Release APK builds but is signed with debug configuration.
- Secret scan covered current checked-out files using targeted patterns, not every historical commit or external secret-scanning service.
