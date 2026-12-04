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
