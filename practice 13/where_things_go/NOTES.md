# Practice 12 — Survive a Restart
Continuation of the supplied `users_api` Practice 11 project.

## Level 1 — Package review (26 November 2026)

1. **shared_preferences** — The verified `flutter.dev` publisher maintains version 2.5.6 (October 2026), supporting Android, iOS, Linux, macOS, web and Windows with 160 pub points and a BSD-3-Clause license; it depends on Flutter and platform-specific preference implementations and is for ordinary settings, not secrets.
2. **flutter_secure_storage** — The `steenbakker.dev` publisher maintains version 11.2.0 (September 2026), supporting Android, iOS, macOS, Windows, Linux and web with 160 pub points and a BSD-3-Clause license; it depends on Flutter and platform secure-storage implementations and is intended for sensitive values such as tokens.
3. **path_provider** — The verified `flutter.dev` publisher maintains version 2.1.6 (June 2026), supporting Android, iOS, Linux, macOS and Windows with 160 pub points and a BSD-3-Clause license; it depends on Flutter and platform path-provider implementations and supplies app Documents paths.
4. **image_picker** — The verified `flutter.dev` publisher maintains version 1.2.4 (October 2026), supporting Android, iOS, Linux, macOS, web and Windows with 160 pub points and Apache-2.0/BSD-3-Clause licensing; it depends on Flutter and platform picker implementations and returns an XFile or null on cancellation.
5. **permission_handler** — The `baseflow.com` publisher maintains version 13.0.2 (September 2026), supporting Android, iOS, web and Windows with 160 pub points and an MIT license; it depends on Flutter, meta and platform permission implementations and exposes permission states and app-settings navigation.
6. **url_launcher** — The verified `flutter.dev` publisher maintains version 6.3.3 (October 2026), supporting Android, iOS, Linux, macOS, web and Windows with 160 pub points and a BSD-3-Clause license; it depends on Flutter and platform launcher implementations and opens mailto, tel and https links.

The assignment's issue-versus-commit check is time-sensitive: the package pages link to the GitHub issue trackers and repositories, but the current issue count and latest commit should be inspected on the day you submit. I have not invented six issue counts or commit dates; record the live counts/date in your notes after opening each repository.

Add all six packages in one command (as requested by the lab):

```bash
flutter pub add shared_preferences flutter_secure_storage path_provider image_picker permission_handler url_launcher
```

### Dependency caret and lockfile

The project originally used `http: ^1.2.2`; this is retained. For a `1.x` package, `^1.2.0` accepts compatible versions from 1.2.0 up to but excluding 2.0.0; it rejects versions below 1.2.0 and 2.0.0 or higher. Without the caret (`http: 1.2.0`), Pub is constrained to exactly 1.2.0. `pubspec.yaml` describes allowed ranges; `pubspec.lock` records the exact resolved dependency graph. Commit the lockfile in an application so teammates and CI resolve the same versions.

Run `flutter pub get`, inspect `pubspec.lock` for the exact resolved `http` version, then run `flutter pub outdated`. Record one package where Latest is newer than the currently resolvable version and explain the SDK or dependency constraint that prevents upgrading. The exact result depends on the installed Flutter/Dart SDK.

### Package evaluation sources

- https://pub.dev/packages/shared_preferences
- https://pub.dev/packages/flutter_secure_storage
- https://pub.dev/packages/path_provider
- https://pub.dev/packages/image_picker
- https://pub.dev/packages/permission_handler
- https://pub.dev/packages/url_launcher

## Level 2 — Settings that persist

`main()` calls `WidgetsFlutterBinding.ensureInitialized()`, reads `darkMode`, `cityFilter` and `avatarPath` from `SharedPreferencesAsync`, and only then calls `runApp`. Nullable preference reads remain nullable or use a default; there is no `!` for a preference read. `SettingsModel.setDark` updates its field and calls `notifyListeners()` before awaiting the preference write. `MaterialApp` selects light or dark theme from the loaded value, so the first frame uses the saved theme. The city dropdown is built from the loaded users' `address.city` values, filters the list, and persists the selected city.

## Level 3 — Secure token

`SecureStore` wraps `FlutterSecureStorage` with `saveToken`, `readToken` and `clear`. The demo login accepts a valid-looking email and a password of at least eight characters, waits one second, and creates `tok_${email.hashCode}`. This is a fake practice token, not real authentication. `main()` reads the token at startup and passes it to `AuthModel`. `ApiClient` reads the token and adds `Authorization: Bearer <token>` to requests itself; the repository and screens do not construct the header. Sign out deletes the token. A debug-only user-detail button copies the token to the clipboard without printing it.

A token saved through preferences would be ordinary preference data (Android preferences storage / iOS preferences domain), not a platform secure-storage item. Depending on backup, rooted/jailbroken device or local device access, ordinary app data may be exposed. iOS Keychain items can sometimes remain after uninstall/reinstall because Keychain storage is separate from the app container. Android secure-storage data can become unavailable if device lock-screen security is removed or changed, depending on the key protection configuration.

## Level 4 — Offline list

`UsersCache` stores `users.json` under `getApplicationDocumentsDirectory()` on native platforms, never a hard-coded path or temporary directory. Flutter Web uses `shared_preferences` browser storage because `dart:io` file access and the native Documents-directory API are not available there. `UserRepository.getAll()` fetches fresh users, saves them to the file and returns `fromCache: false`. Only `NoConnectionException` triggers cache loading. If no file exists, the exception is rethrown and the UI shows an honest offline error. A cached response returns `fromCache: true`, causing the screen to display “Saved data · no connection · Retry”. A successful online retry removes the banner. The current list is also written to cache after a successful POST response.

## Level 5 — Photo, permissions and links

Android declares CAMERA and INTERNET permissions and `<queries>` for mailto, tel and https. iOS `Info.plist` contains `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`. Camera permission is requested only after the user taps Take photo. The code handles granted, denied, permanentlyDenied, restricted, limited and provisional. Permanently denied opens a custom dialog; Open settings calls `openAppSettings()`. Gallery/camera cancellation returns null and leaves the existing avatar unchanged. A gallery image is read with `XFile.readAsBytes()`. Take photo opens `CameraCaptureScreen`, which uses `camera` and `CameraPreview` to access the live device camera, then captures with `takePicture()` and reads bytes. Both are Base64-encoded and stored in preferences. The same bytes-based approach works on Chrome, Android and iOS. User detail links use `mailto:`, `tel:` with the existing `phoneDigits`, and `https://`; `launchUrl`'s Boolean is checked and a SnackBar appears if no app can handle the link.

## Test and submission checklist

1. `flutter pub get`
2. `dart format .`
3. `flutter analyze`
4. `flutter pub outdated`
5. Run on an Android emulator/device and log in using `student@example.com` / `password123`.
6. Load users online once; enable airplane mode; force-stop and reopen. Confirm saved users and stale banner appear. Retry offline (banner remains), then restore internet and Retry (banner disappears).
7. Enable dark mode and select a city; force-stop from the app switcher and reopen. Both must be restored on the first frame.
8. Log in, force-stop and reopen (session remains); sign out and reopen (login screen appears).
9. Choose a gallery image, restart, and verify it remains.
10. Test camera denial and permanently denied. OS prompt counts vary by Android version and permission history; reset app permissions in system settings to repeat the test.
11. Capture your own emulator screenshots named `screenshot_offline_banner.png` and `screenshot_permission_dialog.png`, and commit them.
12. Commit `pubspec.lock`, source, notes and screenshots to the existing Practice 11 GitHub repository.

## Practice 11 compatibility note

The original Practice 11 `User` model, nested address/company types, GET/POST API and new-user form have been retained. JSONPlaceholder simulates POST responses and does not persist new records on its server; the app inserts the returned user into Provider state and the local cache. A later online GET returns the original server dataset, which is expected for this demo API.

---

# Practice 13 — Where Things Go

## Level 1 — Feature-first structure and layer rule

The supplied Practice 11–12 archive already had `core/` and `features/` folders, so those files were retained in their existing feature locations. The users model types are now one class per file: `geo.dart`, `address.dart` and `user.dart`. The user feature owns its repository, model, screens and extracted widgets. `test/` mirrors the users feature and has a separate `test/fakes/` entry point. No `utils.dart` or `helpers.dart` remains.

`tool/check_layers.sh` enforces the two dependency-direction greps. `package:http` is confined to `core/api/` (the transport boundary); widgets/screens do not import it. `package:flutter/material.dart` does not appear in models, repositories or `core/api/`. Run it before each commit:

```bash
tool/check_layers.sh
```

The original ZIP did not contain its `.git` directory, so its earlier Practice 11–12 commit history was not available to continue. The files cannot honestly be represented as the original ten-to-fifteen move commits. Initialize/restore the Git repository before submission and commit each actual move separately; use descriptive messages such as `move users_model to features/users` and `move user_detail_screen to features/users`.

## Level 2 — Repository contract, fake and composition root

`UserRepository` is an `abstract interface class`. `HttpUserRepository` implements it using the `ApiClient` and `UsersCache`; `FakeUserRepository` implements the same contract with two in-memory users and supports `fail` and `delay`. The fake is in `lib/` so it can be selected for a demo, and `test/fakes/fake_user_repository.dart` re-exports that same implementation for tests.

`UsersModel` receives `UserRepository` through its constructor and never creates an HTTP repository. `AuthModel` receives `SecureStore`; `SettingsModel` receives `SharedPreferencesAsync`. `main.dart` is the composition root and has the only `HttpUserRepository(...)` construction. `ApiClient.production` creates the real `http.Client` inside `core/api`, while the normal constructor still accepts an injected client for tests. For demo mode, import `fake_user_repository.dart` in `main.dart` and replace the real repository line with the commented `FakeUserRepository()` line.

The arrange step for the offline model test is now possible: `final model = UsersModel(FakeUserRepository(fail: true));`. With the earlier model that constructed its own repository, that dependency could not be supplied before calling `load()`; the test could not arrange a deterministic offline response.

## Level 3 — Unit tests

The users tests cover:

- `user_test.dart`: valid JSON for user 1 (including `address.city` and `geo.lat` as a `double`) and an invalid string `id` that must throw `TypeError`.
- `users_model_test.dart`: successful load produces two users and clears loading/error; failed fake load stores `NoConnectionException` and clears loading.
- `user_repository_test.dart`: `MockClient` maps 404 to `NotFoundException`, 500 to `ServerException`, `SocketException` to `NoConnectionException`, and a numeric `geo.lat` to `BadResponseException('users: lat is not a String')`.

All repository tests inject `MockClient` and an in-memory `SecureStore` implementation. They do not use the network or secure-storage platform plugin.

## Level 4 — Extracted widgets

The users filter row, empty state and error/retry state are separate const-constructible widgets under `features/users/widgets/`. The app-bar header is `UsersHeader`. The users screen delegates its list to a helper and its `build()` remains below the 60-line limit. Extracted widgets accept the data/callbacks they need rather than reading repository or storage dependencies themselves. A widget can be const, has its own rebuild boundary, is visible by name in DevTools and can be pumped independently in a widget test; a private build method has none of those widget-level properties.

`users_screen_test.dart` arranges a failing fake model, pumps `UsersScreen`, verifies `No connection` and `Retry`, taps Retry and verifies the loading indicator.

## Level 5 — Deliberate bad-lat trace and boundary fix

The contract from JSONPlaceholder is `address.geo.lat` as a JSON string. The deliberate regression is available with:

```bash
dart run tool/reproduce_lat_trace.dart
```

It passes a numeric `lat` to `Geo.fromJson`, which throws a `TypeError` at the strict `as String` cast in `lib/features/users/geo.dart`. The first frame should be `Geo.fromJson`; the path in the real app continues through `User.fromJson`, `HttpUserRepository.getAll` and `UsersModel.load`, with an asynchronous suspension between awaited calls. Record the exact line and column printed by the installed Dart SDK when you run this command; the original ZIP had no captured crash trace, and this environment did not include Flutter/Dart, so an exact runtime column is intentionally not fabricated here.

The failure is fixed at the repository boundary, not by silently coercing the model: `_parseUser` detects a non-string `geo.lat` and throws `BadResponseException('users: lat is not a String')`. `UsersModel` stores API exceptions and the screen displays its generic error view instead of crashing. The repository test asserts that mapping.

There are no `print()` calls in `lib/`. API diagnostics use `dart:developer` `log()` in `ApiClient`. `avoid_print` is enabled by the Flutter lint preset in `analysis_options.yaml`.

## Practice 13 quality checklist

Run these commands from the project root on a machine with the Flutter SDK installed:

```bash
flutter pub get
dart format .
flutter analyze
flutter test
tool/check_layers.sh
```

Expected test inventory: 9 tests (2 model JSON tests, 2 model tests, 4 repository tests and 1 widget test). The uploaded environment used to prepare this archive did not have `flutter` or `dart` executables, so Flutter analysis, formatting and test execution must still be run locally before the GitHub submission. Do not report these checks as green until their actual command output is available.
