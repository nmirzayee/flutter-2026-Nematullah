# Practice 12 — Survive a Restart

## Level 1 — six package verdicts (package pages checked 26 November 2026)

1. **shared_preferences** — Verified publisher `flutter.dev`; current page lists 2.5.6, released about 50 days before this check, Android/iOS/Linux/macOS/web/Windows, 160 pub points, BSD-3-Clause, and platform implementation dependencies; use it only for non-critical preferences.
2. **flutter_secure_storage** — Publisher `steenbakker.dev`; current page lists 11.2.0 (16 September 2026), Android/iOS/macOS/Windows/Linux/web, BSD-3-Clause, and platform secure-storage implementations; it stores sensitive values using platform security such as Android encryption and Apple Keychain.
3. **path_provider** — Verified publisher `flutter.dev`; current page lists 2.1.6, released about five months before this check, Android/iOS/Linux/macOS/Windows, BSD-3-Clause, and platform path-provider implementations; it finds platform-correct app directories.
4. **image_picker** — Verified publisher `flutter.dev`; current page lists 1.2.4, released about 50 days before this check, Android/iOS/Linux/macOS/web/Windows, Apache-2.0/BSD-3-Clause, and platform picker implementations; it returns an XFile and null when the user cancels.
5. **permission_handler** — Publisher `baseflow.com`; current page lists 13.0.2, released about two months before this check, Android/iOS/web/Windows, 160 pub points, MIT, and platform permission implementations; it provides permission statuses and an app-settings action.
6. **url_launcher** — Verified publisher `flutter.dev`; current page lists 6.3.3, released about 53 days before this check, Android/iOS/Linux/macOS/web/Windows, BSD-3-Clause, and platform launcher implementations; it launches supported mailto, tel and https URLs.

**Repository health requirement:** package pages link to source repositories and issue trackers, but an exact live open-issue count versus recent-commit comparison was not captured. Before submitting, open each linked GitHub repository, compare open issues with recent commits, and add one accurate phrase to each verdict. Do not invent issue counts.

### Caret and lockfile

For `http: ^1.2.0`, Pub can resolve compatible versions from 1.2.0 up to but not including 2.0.0. It refuses earlier 1.x versions and 2.0.0 or newer. Without the caret (`http: 1.2.0`), Pub is constrained to exactly 1.2.0. `pubspec.yaml` declares allowed ranges; `pubspec.lock` records exact resolved versions. Commit the lockfile in an application so team members and CI resolve the same versions. Generate it locally using `flutter pub get`; this archive intentionally does not fabricate it.

Run `flutter pub outdated` after dependency resolution. Record a package whose Current/Upgradable/Resolvable/Latest values differ and explain the actual constraint (SDK minimum, breaking major release, or another dependency). This depends on your installed Flutter/Dart SDK and should be captured from your machine.

## Level 2 — settings

`main()` calls `WidgetsFlutterBinding.ensureInitialized()`, reads nullable `darkMode`, `cityFilter`, and `avatarPath` values before `runApp`, and passes them to `SettingsModel`. `setDark` updates state and calls `notifyListeners()` before awaiting the preference write. The MaterialApp theme uses the already-loaded setting, avoiding a light-mode flash. The city dropdown is built from user data and filters the list.

## Level 3 — secure token

`SecureStore` wraps `FlutterSecureStorage` with save/read/clear. The demo accepts a valid email and any password of at least eight characters, waits one second, and creates `tok_<email.hashCode>`; this is a fake teaching token, not real authentication. Startup restores it into `AuthModel`. `ApiClient` reads the token and adds `Authorization: Bearer ...` itself, so neither repository nor screen handles the header. Logout deletes the token. A debug-only detail button copies it to the clipboard; it is not printed in logs.

A token in ordinary shared preferences would be stored as app preference data (Android preferences XML / iOS preferences plist in the app container), not the secure store. Depending on backups, root/jailbreak access or device debugging, it may be exposed. iOS Keychain items can sometimes survive uninstall/reinstall because Keychain is not necessarily removed with the app container. Android secure-storage keys/data may become unreadable or invalidated when device lock-screen security is removed or changed, depending on key protection.

## Level 4 — offline list

`UsersCache` writes JSON to `getApplicationDocumentsDirectory()/users.json`. A successful request updates the file and returns `fromCache: false`. Only `NoConnectionException` triggers fallback. If no file exists, the error is rethrown and the UI shows an honest offline message. Cached results return `fromCache: true` and show “Saved data · no connection” with Retry. A successful retry removes the banner. Documents is for persistent app data; temporary/cache files may be deleted by the operating system.

## Level 5 — photo, permissions and links

Android declares CAMERA and the Android 11+ visibility queries for mailto/tel/https. Merge the camera and photo-library usage descriptions from `ios/Runner/Info.plist.additions` into the existing iOS plist. Camera permission is requested only after the Take photo tap. The status handling covers granted, denied, permanentlyDenied, restricted, limited and provisional. Permanently denied opens the app's own dialog and `openAppSettings()`. A cancelled picker returns null and leaves the previous photo unchanged. A selected image is copied to Documents as `avatar.jpg`; its path is saved in preferences. Email uses `mailto:`, phone uses cleaned digits with `tel:`, and website uses `https://` when missing a scheme. `launchUrl`'s bool is checked and a SnackBar explains when no app can open the link.

## Test and submission checklist

- [ ] `flutter pub get`
- [ ] `dart format .`
- [ ] `flutter analyze` — fix all warnings/errors
- [ ] `flutter pub outdated` — record one package held back and why
- [ ] Load users online once; enable airplane mode; force-stop and reopen: cached list and banner must appear.
- [ ] Retry offline: cached list/banner remain. Restore internet and Retry: banner disappears.
- [ ] Delete/reinstall and open offline: no cached list; honest offline error appears.
- [ ] Enable dark mode and choose a city; force-stop from app switcher and reopen: both restored immediately.
- [ ] Login, force-stop/reopen: still signed in. Sign out and reopen: login screen.
- [ ] Pick gallery photo, restart, confirm it remains.
- [ ] Test camera denial and permanently denied; reset permission in system settings to repeat.
- [ ] Capture `screenshot_offline_banner.png` and `screenshot_permission_dialog.png` from your own emulator and commit them.
- [ ] Commit `pubspec.lock`, NOTES.md, source and screenshots to your Practice 11 GitHub repository.

## Integration note

The uploaded assignment says to continue the Practice 11 repository, but only the Practice 12 instruction document was attached in this chat. This archive is a self-contained implementation using a simple compatible User model and JSONPlaceholder's read-only `/users` endpoint. It does not include your original Practice 11 source or a persistent custom backend. Adapt the model/repository if your Practice 11 classes differ. The current environment has no Flutter SDK, so `flutter pub get`, formatting and analysis could not be run here. Generate the lockfile and screenshots on your computer; do not submit fabricated ones.
