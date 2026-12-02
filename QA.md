# QA Plan and Current Results

**Date:** 2026-12-02
**Branch:** `delov`
**Scope:** P0 persistence, local reports, a development REST API with manual sync, sensor activity recording, and pending-activity reminders. Authentication and rubric-specific flows remain unimplemented.

## Functional flow observed

1. App launches into a sensor-focused home screen.
2. The home screen describes accelerometer, shake-alert, and local-record features.
3. The monitor button opens the live sensor monitor; report actions open local reports.
4. The monitor subscribes to accelerometer events and renders X/Y/Z readings.
5. An axis exceeding the configured threshold displays shake feedback and attempts to play a bundled alert.
6. The manual audio button attempts the same playback and reports playback failures in the UI.
7. Leaving the monitor cancels its timer and stream subscription and disposes the audio player.
8. The report screen reads aggregate counts/history locally and can add an activity that is saved as pending.
9. A newly detected shake is saved as a pending `Sensor` activity.
10. Android schedules a 12-hour periodic check, while iOS schedules a system-managed `BGAppRefreshTask`; either shows a local notification only when pending records exist. The report screen requests notification permission explicitly.

There is no sign-in endpoint or cloud service. The local API supports idempotent activity sync and server-side statistics; sync is initiated manually from reports. Background scheduling and notification delivery still require device-level verification.

## Automated checks performed

| Check | Expected | Result obtained | Status |
|---|---|---|---|
| `dart analyze lib test` | No Dart diagnostics in application/tests | No issues found | PASS |
| `flutter analyze` | Flutter analysis completes | No issues found | PASS |
| `flutter test` | Unit and widget tests pass | 28 tests passed (19 unit, 9 widget), including API CRUD/sync/statistics, local counts by type, reminders, narrow-screen layouts, and form keyboard insets | PASS |
| Android API integration test | Physical Android syncs a pending local activity with the PC-hosted API | `flutter test -d <Android-device> --dart-define=API_BASE_URL=http://<PC-private-IP>:3000/api/v1 integration_test/local_api_sync_test.dart` passed; the APK installed, the local activity was marked synced, and remote statistics reported one activity. The temporary API database was removed afterward. | PASS |
| `flutter build apk --release` | Release variant compiles without debug signing | Latest build succeeded at 50.1 MB; `apksigner` confirmed the APK is unsigned without local keys | PASS (UNSIGNED) |
| Current-worktree and reachable-history secret-pattern scan | No common credential/token/private-key patterns in tracked text files | No matches in 183 reachable text blobs across local refs; heuristic patterns and selected extensions only | PARTIAL |

## Test cases

| ID | Case | Expected result | Result obtained |
|---|---|---|---|
| QA-01 | Launch app | Sensor home is the initial screen | Passed in the Android 16 widget run; the home screen rendered on the connected device. |
| QA-02 | Open sensor monitor | Monitor route appears | Passed in the Android 16 widget run; the home action opened the monitor. |
| QA-03 | Read accelerometer values | X/Y/Z update from stream events | Code path exists; requires device/emulator execution to verify runtime behavior. |
| QA-04 | Sensor stream reports an error | Error state is shown without a crash | Error callback exists; not runtime-tested. |
| QA-05 | Trigger shake threshold | Warning indicator appears and alert playback is attempted | Code path exists; not sensor/audio hardware-tested. |
| QA-06 | Manually play alert | Bundled audio plays or a visible error is shown | Code path and asset exist; not runtime-tested. |
| QA-07 | Leave sensor screen | Timer, subscription, and player are released | Cleanup is implemented in `dispose`; no lifecycle widget test exists. |
| QA-08 | Reopen database with saved record | Saved record remains available | Passed in a file-backed SQLite test after closing and reopening `AppDatabase`; an on-device hot restart was not run. |
| QA-09 | API client and local API | API client decodes JSON, handles errors, and permits private HTTP only in Debug; local API validates and persists activity requests | Client and server tests passed; the API is unauthenticated and intended only for a trusted private network. |
| QA-10 | Report aggregate counts | Local and remote activity counts are shown accurately | DAO and API tests verify type counts; sync service tests verify successful marking and preserves pending state on failure. |
| QA-11 | Widget tests | Tests validate current app behavior | Nine widget tests pass on the host. |
| QA-12 | Android release signing | Release uses a configured private keystore, or is explicitly unsigned if none is configured | Build passed unsigned; `apksigner` confirmed the artifact has no signature. A local test with dummy, incomplete properties failed with the expected explicit error. Signed-artifact verification awaits a private keystore. |
| QA-13 | Shake event persistence | A newly detected shake is added as a pending Sensor activity | Wired to the local repository; requires hardware/emulator sensor test. |
| QA-14 | Pending reminder policy | A reminder is shown only when the local pending count is greater than zero | Unit tests added for positive and zero counts; OS notification delivery is not device-tested. |
| QA-15 | Background scheduling | Android registers a 12-hour interval; iOS registers a system-managed `BGAppRefreshTask` | Registration code and platform configuration added; OS scheduling has not been observed on devices. |
| QA-16 | Narrow sensor-home viewport | Sensor information and navigation remain usable at 320 px width | Widget test passed on host; manual accessibility-text-scale testing remains open. |
| QA-17 | Android-to-PC API sync | Device sends a pending record to the PC-hosted API and reads remote statistics | Passed on the connected Android 16 device over the private LAN. The test confirmed the local record became synced and the API returned one remote activity. |

## Minimum test suite still required

- **Current count:** nineteen unit tests and nine widget tests pass.
- **Still needed:** authentication if the official contract requires it, and migration tests when a schema upgrade is introduced.
- Add device-level sensor/audio, notification permission/delivery, background scheduling, process-restart, and sync conflict/retry checks.

No expected/obtained result is marked as a successful device test unless it was actually run. Sensor/audio checks above are source-inspection results, not hardware QA.
