# Architecture and Requirements Audit

**Project inspected:** `actividad4-sensores-multimedia`
**Branch:** `delov`
**Audit date:** 2026-12-02
**Scope:** Read-only inspection of the current application, dependency manifest, platform configuration, tests, and an Android release build. No application code was changed.

## Scope and evidence

The repository does not contain the official "EcoTrack & RutaSegura Mobile" practice specification. Its README is still the default Flutter template and the app currently presents a product catalog and a sensor demo. Therefore, this audit maps the requirements explicitly listed in the request, not any unavailable rubric. Exact rubric mapping remains pending receipt of the official document.

Evidence inspected: `lib/main.dart`, `lib/presentation/views/catalogo_view.dart`, `lib/presentation/views/monitor_sensores_view.dart`, `test/widget_test.dart`, `pubspec.yaml`, Android release configuration, platform manifests, `README.md`, and tracked assets.

Status meanings:

- **COMPLETO:** the named capability is present in the existing demo scope.
- **PARCIAL:** some relevant foundation exists, but the stated requirement is not satisfied end to end.
- **NO IMPLEMENTADO:** no implementation was found.

## Requirements matrix

| Area / requirement | Status | Evidence and notes |
|---|---|---|
| `presentation` layer | PARCIAL | UI lives in `lib/presentation/views`; app entry point is in `lib/main.dart`. |
| `domain` layer and use cases | NO IMPLEMENTADO | No domain models, repository contracts, or use cases. |
| `data` layer and repository implementations | NO IMPLEMENTADO | No data sources, repositories, or persistence/network adapters. |
| Clean Architecture boundaries | NO IMPLEMENTADO | The sensor view directly owns sensor and audio plugin access; no domain/data separation. |
| Material Design 3 | COMPLETO (base) | `useMaterial3`, seeded `ColorScheme`, and shared card/app-bar themes are configured. |
| Responsive design | PARCIAL | Scrollable layouts and `Expanded` are used; there are no adaptive breakpoints, and product rows use fixed image dimensions. |
| Slivers | NO IMPLEMENTADO | No `CustomScrollView` or sliver widgets found. |
| `Wrap` | NO IMPLEMENTADO | Not used. |
| `GridView` | NO IMPLEMENTADO | Catalog is a vertical list. |
| Forms and form validation | NO IMPLEMENTADO | No forms or form fields found. |
| Loading, empty, and error states | PARCIAL | Sensor error UI exists; no loading/empty states for application data because there is no data flow. |
| SQLite / `sqflite` dependency | NO IMPLEMENTADO | Neither is declared in `pubspec.yaml`; no database code found. |
| DAO, tables, migrations | NO IMPLEMENTADO | No DAO, schema, or migration code found. |
| Serialization (`toMap` / `fromMap`) | NO IMPLEMENTADO | No persistence models found. |
| Parameterized SQL / `whereArgs` | NO IMPLEMENTADO | No SQL exists to inspect. SQL injection is not demonstrated in the current app, but cannot be certified for a nonexistent data layer. |
| Persistence across restart / offline-first | NO IMPLEMENTADO | Catalog data is local constant data inside the widget build; no durable store or sync queue. |
| HTTP REST client and JSON decoding | NO IMPLEMENTADO | No direct HTTP client dependency or request/decoder implementation found. A transitive package in the lockfile is not an application API client. |
| JWT and `Authorization: Bearer` | NO IMPLEMENTADO | No authentication or token handling found. |
| API error handling and `rethrow` | NO IMPLEMENTADO | No API layer exists. Sensor stream errors are displayed; audio playback exceptions are silently ignored. |
| `sensors_plus` accelerometer stream | COMPLETO (demo) | `accelerometerEventStream()` updates X/Y/Z and detects threshold events. |
| Sensor subscription/resource cleanup | COMPLETO (demo) | Subscription and timer are cancelled and `AudioPlayer.dispose()` is called in `dispose()`. |
| `audioplayers` and bundled audio | COMPLETO (demo) | Dependency and `assets/audio/alerta_sacudida.mp3` are present and used. Playback errors are swallowed, so operational error reporting is incomplete. |
| Local notifications | NO IMPLEMENTADO | No plugin or notification flow found. |
| Workmanager/background work | NO IMPLEMENTADO | No plugin or worker registration found. |
| Reports and statistics | NO IMPLEMENTADO | No report, KPI, chart, sync-count, or activity-history module found. |
| Unit tests | NO IMPLEMENTADO | No unit tests found. |
| Widget tests | PARCIAL | One template counter smoke test exists, but it does not match the app and fails. Required two passing widget tests are absent. |
| Static analysis | PARCIAL | `dart analyze lib test` passed with no issues. `flutter analyze` could not run because Windows plugin symlink support is disabled in this environment. |
| Android release build | COMPLETO (build only) | `flutter build apk --release` succeeded and produced a 45.0 MB APK. The configured release signing uses the debug signing config, so this is not a production-ready release. |
| Secret scan | PARCIAL | A targeted scan of the current worktree found no matches for common API-key/token/private-key patterns. This is not a full historical Git scan or a guarantee of no secrets. |
| Official practice compliance | PARCIAL / UNVERIFIED | The official rubric was not present in the repository; the project README still says "A new Flutter project." |

## Architecture and implementation findings

### Existing modules

- **App shell and theme:** `MaterialApp`, a seeded Material 3 color scheme, and shared app-bar/card styling are present.
- **Catalog screen:** five fixed product entries with local images and a route to the sensor monitor.
- **Sensor screen:** live accelerometer values, shake threshold feedback, audio alert, manual playback button, and cleanup of owned resources.
- **Assets:** product/header images and the shake-alert MP3 are declared in `pubspec.yaml`.

### Incomplete or missing modules

- The product does not currently implement EcoTrack or RutaSegura concepts from the requested practice title.
- Business/domain and data layers are absent; plugin and UI responsibilities are concentrated in presentation widgets.
- There is no durable application data, API synchronization, authentication, report aggregation, or background task flow.
- The catalog's `onTap` is empty. The sensor view silently catches audio playback failures.
- Release signing is configured to use the debug key; do not distribute the generated APK as a signed production release.

## Validation results

| Check | Result |
|---|---|
| `dart analyze lib test` | Passed: no issues found. |
| `flutter analyze` | Blocked: Flutter reported that plugin builds require Windows symlink support / Developer Mode. |
| `flutter test` | Failed: the existing `Counter increments smoke test` expects `0` and `1`, neither of which is part of this app. |
| `flutter build apk --release` | Passed: APK built; Gradle emitted a non-fatal Android SDK XML version warning. APK signing is still debug-configured. |
| Secret-pattern scan | No matches in the scanned current worktree; full commit history was not certified. |

## Prioritized closure plan

### P0 — Critical

1. Obtain and map the official practice rubric to acceptance criteria before modeling EcoTrack/RutaSegura features.
2. Define persistence entities and repository contracts from that rubric; implement SQLite with `sqflite`, DAO boundaries, `toMap`/`fromMap`, schema versioning, and migrations.
3. Use parameterized operations (`whereArgs`) and avoid constructing SQL statements from untrusted input.
4. Implement offline-first repositories and durable pending/synced state; prove records survive app restart/hot restart.
5. Add focused persistence and DAO tests, including filtering, migration, serialization, and restart behavior.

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
- No local database or API exists yet; persistence, sync, authentication, and report requirements remain open.
- Existing widget test is red.
- Release APK builds but is signed with debug configuration.
- Secret scan covered current checked-out files using targeted patterns, not every historical commit or external secret-scanning service.
