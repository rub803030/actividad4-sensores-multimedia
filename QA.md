# QA Plan and Current Results

**Date:** 2026-12-02
**Branch:** `delov`
**Scope:** Baseline audit only. No application implementation was changed.

## Functional flow observed

1. App launches into a static product catalog.
2. Catalog images and product cards render from bundled assets.
3. The sensor icon opens the sensor monitor.
4. The monitor subscribes to accelerometer events and renders X/Y/Z readings.
5. An axis exceeding the configured threshold displays shake feedback and attempts to play a bundled alert.
6. The manual audio button attempts the same playback.
7. Leaving the monitor cancels its timer and stream subscription and disposes the audio player.

There is no sign-in, API, database, report, notification, or background-sync flow to exercise yet.

## Automated checks performed

| Check | Expected | Result obtained | Status |
|---|---|---|---|
| `dart analyze lib test` | No Dart diagnostics in application/tests | No issues found | PASS |
| `flutter analyze` | Flutter analysis completes | Blocked because Windows plugin symlink support is disabled | BLOCKED |
| `flutter test` | All tests describe and pass the current UI | Template counter test expects absent `0`/`1` text and fails | FAIL |
| `flutter build apk --release` | Release APK builds | APK produced (45.0 MB); debug signing configuration remains | PASS WITH RELEASE RISK |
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
| QA-08 | Restart app with saved record | Saved record remains available | Not applicable: no persistent records/database exist. |
| QA-09 | API sync and JWT authorization | Request carries Bearer token and handles failures | Not applicable: no app API client/auth flow exists. |
| QA-10 | Report aggregate counts | Totals, synced/pending counts, history, and statistics are accurate | Not applicable: no reports or persisted records exist. |
| QA-11 | Existing widget test | Test validates current app behavior | Fails because it is an obsolete counter template test. |
| QA-12 | Android release build | APK can be assembled | Passed; production signing is not configured. |

## Minimum test suite still required

- **Unit tests (at least 3):** serialization/DAO behavior, repository offline-first behavior, and API/auth error handling once those modules exist.
- **Widget tests (at least 2):** primary catalog/report screen and a meaningful form or sensor/report state transition, based on the official rubric.
- Add database migration/restart tests and sync conflict/retry tests when those features are implemented.

No expected/obtained result is marked as a successful device test unless it was actually run. Sensor/audio checks above are source-inspection results, not hardware QA.
