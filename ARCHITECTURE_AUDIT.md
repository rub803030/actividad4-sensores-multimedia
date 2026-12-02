# Architecture and Requirements Audit

**Project inspected:** `actividad4-sensores-multimedia`
**Branch:** `delov`
**Audit date:** 2026-12-02
**Scope:** Initial read-only audit followed by the P0 persistence implementation. The current status below reflects code and tests after that implementation.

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
| Forms and form validation | NO IMPLEMENTADO | No forms or form fields found. |
| Loading, empty, and error states | PARCIAL | Sensor error UI exists; no loading/empty states for application data because there is no data flow. |
| SQLite / `sqflite` dependency | COMPLETO (base) | `sqflite` is declared; versioned v1 database stores activity records locally. |
| DAO, tables, migrations | PARCIAL | DAO and schema exist; database creation/upgrade hooks are versioned, but no historical schema migration is yet required or tested. |
| Serialization (`toMap` / `fromMap`) | COMPLETO (activity record) | Entity stores UTC ISO-8601 timestamps and integer sync state. |
| Parameterized SQL / `whereArgs` | COMPLETO (current DAO) | ID filters use `whereArgs`; inserts use sqflite value binding; the aggregate query has fixed SQL and no external values. A malicious-looking description test remains stored as data. |
| Persistence across restart / offline-first | PARCIAL | Local repository writes records as pending, provides history/stats, and survives closing/reopening the DB. No app UI or remote sync flow consumes it yet; mobile hot restart was not device-tested. |
| HTTP REST client and JSON decoding | NO IMPLEMENTADO | No direct HTTP client dependency or request/decoder implementation found. A transitive package in the lockfile is not an application API client. |
| JWT and `Authorization: Bearer` | NO IMPLEMENTADO | No authentication or token handling found. |
| API error handling and `rethrow` | NO IMPLEMENTADO | No API layer exists. Sensor stream errors are displayed; audio playback exceptions are silently ignored. |
| `sensors_plus` accelerometer stream | COMPLETO (demo) | `accelerometerEventStream()` updates X/Y/Z and detects threshold events. |
| Sensor subscription/resource cleanup | COMPLETO (demo) | Subscription and timer are cancelled and `AudioPlayer.dispose()` is called in `dispose()`. |
| `audioplayers` and bundled audio | COMPLETO (demo) | Dependency and `assets/audio/alerta_sacudida.mp3` are present and used. Playback errors are swallowed, so operational error reporting is incomplete. |
| Local notifications | NO IMPLEMENTADO | No plugin or notification flow found. |
| Workmanager/background work | NO IMPLEMENTADO | No plugin or worker registration found. |
| Reports and statistics | NO IMPLEMENTADO | No report, KPI, chart, sync-count, or activity-history module found. |
| Unit tests | PARCIAL | Six focused unit tests cover serialization, DAO insert/counts, SQL-looking input, DB reopen, and pending repository writes; no API/auth tests yet. |
| Widget tests | COMPLETO (minimum count) | Two passing widget tests cover the catalog and navigation to the sensor monitor. Report UI tests remain for later. |
| Static analysis | COMPLETO (Dart sources) | `dart analyze lib test` passed with no issues. `flutter analyze` could not run because Windows plugin symlink support is disabled in this environment. |
| Android release build | COMPLETO (build only) | `flutter build apk --release` succeeded and produced a 45.1 MB APK. The configured release signing uses the debug signing config, so this is not a production-ready release. |
| Secret scan | PARCIAL | A targeted scan of the current worktree found no matches for common API-key/token/private-key patterns. This is not a full historical Git scan or a guarantee of no secrets. |
| Official practice compliance | PARCIAL / UNVERIFIED | The official rubric was not present in the repository; the project README still says "A new Flutter project." |

## Architecture and implementation findings

### Existing modules

- **App shell and theme:** `MaterialApp`, a seeded Material 3 color scheme, and shared app-bar/card styling are present.
- **Catalog screen:** five fixed product entries with local images and a route to the sensor monitor.
- **Sensor screen:** live accelerometer values, shake threshold feedback, audio alert, manual playback button, and cleanup of owned resources.
- **Activity persistence slice:** generic `ActivityRecord` entity, versioned SQLite database, DAO, repository contract/implementation, local pending state, and aggregate counts. It is not yet wired to presentation or a network sync service.
- **Assets:** product/header images and the shake-alert MP3 are declared in `pubspec.yaml`.

### Incomplete or missing modules

- The product does not currently implement EcoTrack or RutaSegura concepts from the requested practice title.
- Domain/data now exist only for generic activity persistence; rubric-specific EcoTrack/RutaSegura flows are still absent.
- The database/repository is not yet used by a screen. API synchronization, authentication, report UI, and background task flow remain absent.
- The catalog's `onTap` is empty. The sensor view silently catches audio playback failures.
- Release signing is configured to use the debug key; do not distribute the generated APK as a signed production release.

## Validation results

| Check | Result |
|---|---|
| `dart analyze lib test` | Passed: no issues found. |
| `flutter analyze` | Blocked: Flutter reported that plugin builds require Windows symlink support / Developer Mode. |
| `flutter test` | Passed: 8 tests (6 unit, 2 widget). Includes persistence after DB close/reopen and SQL-looking text stored as data. |
| `flutter build apk --release` | Passed: APK built at 45.1 MB. APK signing is still debug-configured. |
| Secret-pattern scan | No matches in the scanned current worktree; full commit history was not certified. |

## Prioritized closure plan

### P0 — Critical

1. Obtain and map the official practice rubric to acceptance criteria before modeling EcoTrack/RutaSegura-specific records.
2. Extend the generic activity entity/schema/repository only as required by that rubric; current SQLite v1/DAO/serialization base is in place.
3. Keep all filters parameterized and preserve the current invariant that user data is passed as values, never SQL text.
4. Wire local-first writes/history into real app flows and add remote sync only after the API contract is known.
5. Add migration tests when a schema version changes; current tests cover serialization, counts, SQL-looking data, and database reopen.

### P1 — Important

1. Add the REST client and JSON serialization at the data boundary; explicitly model HTTP and decoding failures.
2. Implement JWT handling and Bearer authorization using an appropriate secure token-storage strategy; do not commit secrets.
3. Add sync/error/retry behavior consistent with the official API and offline requirements.
4. Implement reports for total, synchronized, and pending records, activity history, and aggregate statistics.
5. Replace the stale counter test and establish at least three unit tests and two widget tests for real app behavior.

### P2 — Improvement / user experience

1. Refine Material 3 components, responsive layouts, typography, and consistent card patterns without moving business logic into UI.
2. Add explicit loading, empty, and recoverable error states; implement the screens/forms required by the official rubric.
3. Integrate sensor and audio flows with the application's actual records and user journeys; surface audio failures instead of silently ignoring them.
4. Add notifications and Workmanager only for documented background-use cases, with lifecycle and permission tests.
5. Replace debug release signing with managed production signing configuration and document reproducible release steps.

## Residual risks

- The official specification is unavailable, so requirement completeness cannot be certified.
- The current app is a sensor/multimedia catalog demo rather than a visible EcoTrack/RutaSegura implementation.
- Persistence is implemented for a generic activity record but is not yet wired into application screens or real use cases.
- API sync, authentication, report UI, and background work remain open.
- Release APK builds but is signed with debug configuration.
- Secret scan covered current checked-out files using targeted patterns, not every historical commit or external secret-scanning service.
