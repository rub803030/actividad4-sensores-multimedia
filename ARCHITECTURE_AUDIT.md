# Architecture and Requirements Audit

**Project inspected:** `actividad4-sensores-multimedia`
**Branch:** `delov`
**Audit date:** 2026-12-02
**Scope:** Initial read-only audit followed by P0 persistence and P1 API/report foundations. The current status below reflects code and tests after those changes.

## Scope and evidence

The repository does not contain the official "EcoTrack & RutaSegura Mobile" practice specification. The app currently provides a sensor-focused home screen, an accelerometer/audio demo, and local activity reports. Therefore, this audit maps the requirements explicitly listed in the request, not any unavailable rubric. Exact rubric mapping remains pending receipt of the official document.

Evidence inspected: `lib/main.dart`, `lib/presentation/views/sensor_home_view.dart`, `lib/presentation/views/monitor_sensores_view.dart`, `lib/domain/`, `lib/data/`, `test/`, `pubspec.yaml`, Android release configuration, platform manifests, `README.md`, and tracked assets.

Status meanings:

- **COMPLETO:** the named capability is present in the existing demo scope.
- **PARCIAL:** some relevant foundation exists, but the stated requirement is not satisfied end to end.
- **NO IMPLEMENTADO:** no implementation was found.

## Requirements matrix

| Area / requirement | Status | Evidence and notes |
|---|---|---|
| `presentation` layer | PARCIAL | UI lives in `lib/presentation/views`; app entry point is in `lib/main.dart`. |
| `domain` layer and use cases | PARCIAL | Generic activity entity, stats value, and repository contract exist; rubric-specific use cases/entities remain undefined. |
| `data` layer and repository implementations | PARCIAL | SQLite database, DAO, and local repository exist; a development API adapter supports manual activity sync and remote statistics, but not a full remote repository. |
| Clean Architecture boundaries | PARCIAL | Activity persistence separates domain/data and is injected into reports and the sensor monitor; sensor/audio plugins remain directly used by presentation. |
| Material Design 3 | COMPLETO (base) | `useMaterial3`, seeded `ColorScheme`, and shared card/app-bar themes are configured. |
| Responsive design | PARCIAL | Sensor home, monitor, and report flows have narrow-screen coverage; device-level layouts and accessibility text scaling still need broader validation. |
| Slivers | NO IMPLEMENTADO | No `CustomScrollView` or sliver widgets found. |
| `Wrap` | COMPLETO (selected layouts) | Used for report metrics and responsive report content. |
| `GridView` | NO IMPLEMENTADO | The sensor home and report screens use vertical lists. |
| Forms and form validation | PARCIAL | Activity entry form validates required description; EcoTrack/RutaSegura-specific forms remain unknown. |
| Loading, empty, and error states | COMPLETO (reports) | Reports provide loading, empty history, retryable error, and activity-save feedback states. |
| SQLite / `sqflite` dependency | COMPLETO (base) | `sqflite` is declared; versioned v1 database stores activity records locally. |
| DAO, tables, migrations | PARCIAL | DAO and schema exist; database creation/upgrade hooks are versioned, but no historical schema migration is yet required or tested. |
| Serialization (`toMap` / `fromMap`) | COMPLETO (activity record) | Entity stores UTC ISO-8601 timestamps and integer sync state. |
| Parameterized SQL / `whereArgs` | COMPLETO (current DAO) | ID filters use `whereArgs`; inserts use sqflite value binding; the aggregate query has fixed SQL and no external values. A malicious-looking description test remains stored as data. |
| Persistence across restart / offline-first | PARCIAL | Local repository writes records as pending and survives reopening the DB. Reports can manually sync pending records to the local API; no automatic sync or conflict resolution exists. |
| HTTP REST client and JSON decoding | PARCIAL | Reusable `http` client decodes JSON and supports CRUD verbs; a Node/Express/SQLite development API provides the activity endpoints. |
| JWT and `Authorization: Bearer` | PARCIAL | The client can attach a stored Bearer token, but the local API has no authentication or token issuance. |
| API error handling and `rethrow` | COMPLETO (local API flow) | Client surfaces HTTP, network, timeout, and malformed-JSON failures; sync failures leave local records pending and are shown in the UI. Sensor and audio failures also display in the monitor. |
| `sensors_plus` accelerometer stream | COMPLETO (demo + local record) | `accelerometerEventStream()` updates X/Y/Z, detects threshold events, and stores each new shake indicator as a pending local activity. |
| Sensor subscription/resource cleanup | COMPLETO (demo) | Subscription and timer are cancelled and `AudioPlayer.dispose()` is called in `dispose()`. |
| `audioplayers` and bundled audio | COMPLETO (demo) | Dependency and `assets/audio/alerta_sacudida.mp3` are present and used. Playback errors are shown in the monitor. |
| Local notifications | PARCIAL | Runtime permission can be requested on Android/iOS; a local reminder is posted only when the background check finds pending activities. OS delivery is not device-tested. |
| Workmanager/background work | PARCIAL | Android uses a 12-hour periodic interval; iOS registers a permitted `BGAppRefreshTask` whose cadence is system-controlled. Both check local pending records only; synchronization remains manual. |
| Reports and statistics | PARCIAL | Material 3 screen shows local totals, synced/pending counts, type distribution, history, and remote API counts when configured; rubric-specific metrics remain pending. |
| Unit tests | PARCIAL | Nineteen unit tests cover persistence, validation, REST client behavior, idempotent sync, remote statistics, and reminder policy; no authentication or production API tests exist. |
| Widget tests | COMPLETO (minimum count) | Nine passing widget tests cover the sensor home, monitor/report/API sync, responsive layouts, form usability with keyboard insets, audio error feedback, and local activity registration/history. |
| Static analysis | COMPLETO | `dart analyze lib test` and standard `flutter analyze` passed with no issues. |
| Android release build | COMPLETO (unsigned local build) | Release compiles without using the debug key; with no local signing properties, the resulting APK is unsigned. |
| Android release signing | PARCIAL | Release builds use a private `android/key.properties` keystore when configured; without it, artifacts are unsigned. Incomplete properties fail explicitly (verified with dummy values); no production keystore has been supplied or tested. |
| Secret scan | PARCIAL | No configured provider-token, private-key, or credential-assignment patterns matched across 183 reachable text blobs in local Git refs. The heuristic and file-extension scope cannot prove that no secrets exist. |
| Official practice compliance | PARCIAL / UNVERIFIED | The official rubric was not present in the repository; the README now documents the current demo scope and outstanding rubric/API dependencies. |

## Architecture and implementation findings

### Existing modules

- **App shell and theme:** `MaterialApp`, a seeded Material 3 color scheme, and shared app-bar/card styling are present.
- **Sensor home:** describes the accelerometer, shake alerts, and local records, with routes to the live monitor and reports.
- **Sensor screen:** live accelerometer values, shake threshold feedback, audio alert, manual playback button, and cleanup of owned resources.
- **Activity persistence slice:** generic `ActivityRecord` entity, versioned SQLite database, DAO, repository contract/implementation, local pending state, aggregate counts, report UI, and shake-event recording.
- **Reports/API:** report screen reads and writes through the local repository, manually syncs pending activities, and displays server counts when configured. The backend has activity CRUD and aggregate endpoints; it does not implement login or cloud deployment.
- **Assets:** the sensor header image and shake-alert MP3 are declared in `pubspec.yaml`.

### Incomplete or missing modules

- The app does not currently implement EcoTrack or RutaSegura concepts from the requested practice title.
- Domain/data now exist only for generic activity persistence; rubric-specific EcoTrack/RutaSegura flows are still absent.
- Report entry/history and shake events use a deliberately generic activity shape because the official schema is unavailable. Login/refresh and production deployment remain absent.
- Sensor recording and audio playback failures display an error state.
- Release signing is not production-ready until a private upload keystore is configured and a signed artifact is verified.

## Validation results

| Check | Result |
|---|---|
| `dart analyze lib test` | Passed: no issues found. |
| `flutter analyze` | Passed: no issues found. |
| `flutter test` | Passed: 28 tests (19 unit, 9 widget), including local API sync/statistics and compact sensor-home/monitor/report/form viewports. |
| `flutter build apk --release` | Passed at 50.1 MB without `android/key.properties`; `apksigner` confirmed the artifact is unsigned and does not verify for installation/distribution. |
| Secret-pattern scan | No matches in 183 reachable text blobs across local refs; heuristic and selected-text-file scan only. |

## Prioritized closure plan

### P0 — Critical

1. Obtain and map the official practice rubric to acceptance criteria before finalizing EcoTrack/RutaSegura-specific records or API paths.
2. Extend the generic activity entity/schema/repository only as required by that rubric; SQLite v1/DAO/serialization and local report UI are in place.
3. Keep all filters parameterized and preserve the current invariant that user data is passed as values, never SQL text.
4. Wire local-first writes/history into real app flows and add remote sync only after the API contract is known.
5. Add migration tests when a schema version changes; current tests cover serialization, counts, SQL-looking data, and database reopen.

### P1 — Important

1. Map the generic local API routes and activity payload to the official practice rubric when provided.
2. Implement login/token refresh if required; the current local API intentionally has no authentication.
3. Add background sync and conflict/error resolution if required by the official offline requirements.
4. Refine the local report screen once official metrics and record types are known; local totals, status counts, history, and progress are present.
5. Run the added Android-to-PC API integration test after device installation is approved; add auth integration only if the rubric requires it.

### P2 — Improvement / user experience

1. Refine Material 3 components and responsive layouts; sensor home, monitor, and reports have narrow-screen coverage, while wider UX review remains.
2. Add explicit loading, empty, and recoverable error states; implement the screens/forms required by the official rubric.
3. Integrate sensor shake events into the local activity history and surface audio/persistence errors; added for the generic record model.
4. Add pending-activity notifications and a Workmanager check; Android/iOS registration and permission request are implemented, but device delivery and OS scheduling remain unverified.
5. Configure a private upload keystore locally and verify a signed release; environment-specific steps are in `RELEASE.md`.

## Residual risks

- The official specification is unavailable, so requirement completeness cannot be certified.
- The current app is a local sensor/multimedia demo rather than a visible EcoTrack/RutaSegura implementation.
- Persistence and a generic local report flow are wired together, but still need the official record schema.
- The local API is unauthenticated and development-only; production HTTPS, authentication, deployment, and automatic sync remain open.
- Android-to-PC API synchronization remains unverified because installation of the test APK was canceled on the device.
- No production keystore is available; unsigned builds are intentional until private signing properties are configured.
- Android release builds pass with a Flutter warning that `workmanager_android` still applies the Kotlin Gradle Plugin; future Flutter versions may require a plugin update.
- Secret scan covered reachable text blobs matching selected file extensions and common credential patterns; it was not an external scanner and cannot certify that all secret formats or unreachable objects are clear.
