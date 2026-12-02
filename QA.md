# QA Plan and Current Results

**Date:** 2026-12-02
**Branch:** `delov`
**Scope:** P0 persistence implementation and existing catalog/sensor UI. The official API and rubric-specific flows remain unimplemented.

## Functional flow observed

1. App launches into a static product catalog.
2. Catalog images and product cards render from bundled assets.
3. The sensor icon opens the sensor monitor.
4. The monitor subscribes to accelerometer events and renders X/Y/Z readings.
5. An axis exceeding the configured threshold displays shake feedback and attempts to play a bundled alert.
6. The manual audio button attempts the same playback.
7. Leaving the monitor cancels its timer and stream subscription and disposes the audio player.

The activity repository/database can be exercised by tests, but it is not yet connected to a screen. There is no sign-in, API, report UI, notification, or background-sync flow to exercise yet.

## Automated checks performed

| Check | Expected | Result obtained | Status |
|---|---|---|---|
| `dart analyze lib test` | No Dart diagnostics in application/tests | No issues found | PASS |
| `flutter analyze` | Flutter analysis completes | Blocked because Windows plugin symlink support is disabled | BLOCKED |
| `flutter test` | Unit and widget tests pass | 8 tests passed (6 unit, 2 widget), including SQLite persistence, counts, SQL-looking input, and current screen navigation | PASS |
| `flutter build apk --release` | Release APK builds | APK produced (45.1 MB); debug signing configuration remains | PASS WITH RELEASE RISK |
| Current-worktree secret-pattern scan | No obvious credential/token/private-key pattern match | No matches observed; not a full Git history scan | PARTIAL |

## Test cases

| ID | Case | Expected result | Result obtained |
|---|---|---|---|
| QA-01 | Launch app | Catalog is the home screen | Not separately exercised on a device; inferred from `MyApp.home`. |
| QA-02 | Open sensor monitor | Monitor route appears | Not device-tested in this audit. |
| QA-03 | Read accelerometer values | X/Y/Z update from stream events | Code path exists; requires device/emulator execution to verify runtime behavior. |
| QA-04 | Sensor stream reports an error | Error state is shown without a crash | Error callback exists; not runtime-tested. |
| QA-05 | Trigger shake threshold | Warning indicator appears and alert playback is attempted | Code path exists; not sensor/audio hardware-tested. |
| QA-06 | Manually play alert | Bundled audio plays | Code path and asset exist; not runtime-tested. Playback errors are currently swallowed. |
| QA-07 | Leave sensor screen | Timer, subscription, and player are released | Cleanup is implemented in `dispose`; no lifecycle widget test exists. |
| QA-08 | Reopen database with saved record | Saved record remains available | Passed in a file-backed SQLite test after closing and reopening `AppDatabase`; an on-device hot restart was not run. |
| QA-09 | API sync and JWT authorization | Request carries Bearer token and handles failures | Not applicable: no app API client/auth flow exists. |
| QA-10 | Report aggregate counts | Totals, synced/pending counts, history, and statistics are accurate | DAO aggregate total/synced/pending counts passed; no report screen or end-user history UI exists yet. |
| QA-11 | Widget tests | Tests validate current app behavior | Two widget tests pass for catalog rendering and navigation to the sensor screen. |
| QA-12 | Android release build | APK can be assembled | Passed; production signing is not configured. |

## Minimum test suite still required

- **Current count:** six unit tests and two widget tests pass.
- **Still needed:** API/auth error tests, report-screen tests, and migration tests when a schema upgrade is introduced.
- Add device-level sensor/audio, process-restart, and sync conflict/retry checks when those flows are wired.

No expected/obtained result is marked as a successful device test unless it was actually run. Sensor/audio checks above are source-inspection results, not hardware QA.
