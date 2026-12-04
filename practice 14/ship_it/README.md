# Users — Practice 11–14

This project continues the supplied Practice 11 app and adds Practice 12 persistence,
secure authentication, offline caching, profile photo permissions and external links.

## Run

```bash
flutter pub get
dart format .
flutter analyze
flutter run
```

Demo login:
- Email: `student@example.com`
- Password: `password123`

## Practice 12 features

- `SharedPreferencesAsync`: dark mode, city filter and avatar path.
- `flutter_secure_storage`: fake login token.
- `ApiClient`: adds `Authorization: Bearer ...` automatically when a token exists.
- `UsersCache`: `users.json` in the app Documents directory.
- `image_picker` + `permission_handler`: gallery/camera and denied-forever flow.
- `url_launcher`: email, phone and website links.

See `NOTES.md` for package review, test instructions and defence notes.

JSONPlaceholder is a mock API: POST returns a simulated created object but does not
persist it on the server. The application keeps the created item in the current Provider
list and local cache; a fresh server GET returns the server's original list.

### Real camera capture

- **Choose photo** opens the gallery/file picker.
- **Take photo** opens `CameraCaptureScreen` with a live `CameraPreview` from the `camera` package and a Capture photo button.
- On Chrome, allow camera access in the browser permission prompt. The app must run on `http://localhost` or HTTPS for browser camera access.
- On Android/iOS, the app requests camera permission before opening the live preview.


## Practice 13 — Where Things Go

- Feature-first users files, with `Geo`, `Address` and `User` separated into their own files.
- `UserRepository` contract with `HttpUserRepository` and an in-memory `FakeUserRepository`.
- Constructor injection and `main.dart` as the composition root; HTTP client creation stays in `core/api`.
- Nine focused tests: JSON parsing, model state, HTTP exception mapping, malformed `geo.lat`, and the offline Retry widget.
- Extracted users header, filter, empty and error widgets; `tool/check_layers.sh` enforces dependency direction.
- `NOTES.md` documents the deliberate bad-lat trace, repository-boundary fix, test design and Git-history limitation.

### Practice 13 verification output

The source ZIP did not include `.git` or `pubspec.lock`. The preparation environment did not have Flutter/Dart installed, so the following Flutter commands are recorded as **not run**, not falsely marked green. Run them locally before submitting:

```text
flutter analyze: NOT RUN (Flutter SDK unavailable in preparation environment)
dart format .: NOT RUN (Dart SDK unavailable in preparation environment)
flutter test: NOT RUN (Flutter SDK unavailable in preparation environment; 9 tests were included at Practice 13, 11 after Practice 14)
tool/check_layers.sh: PASS (exit 0; no output)
```


## Practice 14 — Ship It

Identity `kz.nematullah.users` · version `1.0.1+2` · signed with my own upload key ·
host baked in at build time · About screen in **Settings → About**.

### Four ways to run

```bash
# 1. Defaults: ENV=local, public JSONPlaceholder host
flutter run

# 2. No network at all: in-memory FakeUserRepository (two users)
flutter run --dart-define=USE_FAKES=true

# 3. Local environment file
flutter run --dart-define-from-file=env/local.json

# 4. Production release APK
flutter build apk --release --dart-define-from-file=env/prod.json
```

Ad-hoc overrides also work, e.g.
`flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid`
(About shows both; the users list shows the offline view).

### Release build (Level 5)

```bash
tool/build_release.sh
# = flutter build apk --release --split-per-abi --obfuscate \
#     --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
#   then copies app-arm64-v8a-release.apk + symbols/ into releases/<version>/
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

`releases/` and `build/symbols/` are gitignored; the APK is published as a GitHub Release
**v1.0.1** titled with the pubspec version.

### Pre-release checklist (fourteen boxes)

Change `[ ]` to `[x]` only after you have checked the box yourself; the proof after each line is what shows it.

- [ ] **1.** applicationId is reverse-domain and mine: `kz.nematullah.users` (never `com.example`) — proof: `android/app/build.gradle.kts`
- [ ] **2.** minSdk / targetSdk / versionCode / versionName come from `flutter.*` — proof: `build.gradle.kts`
- [ ] **3.** Version bumped since the last build: `1.0.1+2`, build number went up — proof: `pubspec.yaml`, About
- [ ] **4.** `.gitignore` covers `*.jks`, `*.keystore`, `android/key.properties` before the key existed — proof: `git log -- .gitignore`
- [ ] **5.** Upload keystore created outside the repo and backed up off this laptop — proof: NOTES.md (location only)
- [ ] **6.** Release signed with my key, not the debug key — proof: `keytool -printcert` in NOTES.md
- [ ] **7.** No keystore/key.properties ever committed — proof: `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` → empty
- [ ] **8.** Host comes from the build (`--dart-define-from-file=env/prod.json`); About shows `release · prod` — proof: `screenshot_about_release.png`
- [ ] **9.** Developer-only UI gated by `kDebugMode`; no `print()` in `lib/` — proof: `settings_screen.dart`, `grep -rn "print(" lib/`
- [ ] **10.** INTERNET permission in the **main** AndroidManifest — proof: `android/app/src/main/AndroidManifest.xml`
- [ ] **11.** App name "Users", own adaptive icon, own splash (Android 12 included) — proof: home-screen screenshot
- [ ] **12.** Built with `--obfuscate --split-debug-info`; symbols archived with the APK — proof: `releases/1.0.1+2/symbols/`
- [ ] **13.** Installed from the file on a real phone over mobile data: first launch, airplane mode, denied camera, rotate, About — proof: `screenshot_about_release.png`
- [ ] **14.** `flutter analyze` 0 · `dart format .` clean · `flutter test` green · `tool/check_layers.sh` empty — proof: terminal output

GitHub Release page: `screenshot_release_page.png`.

> Compare these fourteen lines with the checklist on the lecture slide and adjust any
> wording so they match the lecture exactly.
