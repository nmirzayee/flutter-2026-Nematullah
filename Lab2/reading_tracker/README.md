# Reading Tracker

A Flutter reading tracker for Mobile Development Lab 2. You search the
**Open Library** catalogue, open a book and add it to **your shelf**. The
shelf is stored on a **MockAPI** CRUD backend: status, pages read, rating,
review and date. The app keeps working offline with a cached catalogue and
a stale banner, and runs with no network at all with `USE_FAKES=true`.

| Catalogue | My shelf |
|---|---|
| ![Catalogue](docs/screenshots/catalogue.png) | ![Shelf](docs/screenshots/shelf.png) |

## Run

```bash
flutter pub get

# Real APIs (Open Library + MockAPI + dummyjson sign-in)
flutter run --dart-define-from-file=env/dev.json

# No network at all - every repository is a Fake (the defence setup)
flutter run --dart-define=USE_FAKES=true

# Web (Chrome): works too; the profile photo is kept as a data: URL
flutter run -d chrome --dart-define=USE_FAKES=true

# Tests: all offline
flutter test

# Release APK (see docs/release.md)
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=symbols/1.0.1 --dart-define-from-file=env/prod.json
```

Demo sign-in with real APIs: `emilys` / `emilyspass` or `michaelw` /
`michaelwpass`. With fakes: `nematullah` / `Nematullah2026` or `tamana` /
`Tamana2026`; any other password shows the server error "Invalid
credentials".

**One command for every check** (Windows PowerShell), results saved in
`docs/checks/`:

```powershell
powershell -ExecutionPolicy Bypass -File tool\check.ps1
powershell -ExecutionPolicy Bypass -File tool\release.ps1 -Version 1.0.0 -Build 1
powershell -ExecutionPolicy Bypass -File tool\release.ps1 -Version 1.0.1 -Build 2
```

## Architecture in five lines

1. `lib/core/` holds the shared parts: `api/` (ApiClient + sealed
   ApiException), `storage/` (SecureStore), `widgets/` (the four list
   states), `env.dart`.
2. `lib/features/<name>/` holds `models/`, `data/` (an interface, an Http...
   and a Fake... repository), `state/` (one ChangeNotifier), `screens/` and
   `widgets/`. The features are auth, catalogue, collection, settings and
   home.
3. Data flows Screen -> ChangeNotifier -> Repository -> ApiClient -> server;
   errors come back as one sealed `ApiException`.
4. `main.dart` is the composition root: the only file that names Http... or
   Fake... classes. Settings are read before `runApp`.
5. `test/` mirrors `lib/`. `tool/check_layers.sh` checks that only
   `core/api` and `*_repository.dart` import `package:http`.

## Tests

**84 tests**, offline, in a few seconds: fromJson valid and wrong type for
every model, MockClient mappings (401/404/400/500, SocketException,
timeout, bad JSON), data and NoConnection rules for each ChangeNotifier,
the offline cache, and widget tests for both lists (error + Retry, empty +
action), the form's PopScope and the grid breakpoint.

Full output: [`docs/checks/flutter_test.txt`](docs/checks/flutter_test.txt)
(written by `tool/check.ps1`).

## Static analysis (R37)

Outputs: [`docs/checks/flutter_analyze.txt`](docs/checks/flutter_analyze.txt)
and [`docs/checks/dart_format.txt`](docs/checks/dart_format.txt), written by
`tool/check.ps1` (expected: `No issues found!` and `0 changed`).

## Team

| Area | Owner | Reviewer |
|---|---|---|
| core/api, catalogue, settings, release | Mirzayee Nematullah | Alizada Tamana |
| core/storage, collection, auth, home, docs | Alizada Tamana | Mirzayee Nematullah |

The full table and the workflow are in [TEAM.md](TEAM.md).

## Decisions

1. All HTTP goes through one `ApiClient` with a 10-second timeout, and the
   Bearer token is read there from secure storage, so no screen or
   repository ever sees it. (Mirzayee Nematullah)
2. `ApiException` is sealed, and screens switch on it without a default, so
   adding a 429 case will not compile until every screen handles it.
   (Mirzayee Nematullah)
3. The last good catalogue list is cached per query as a JSON file in the
   documents directory, and it is used only when there is no connection,
   with a banner saying how old it is. (Mirzayee Nematullah)
4. The detail screen owns its notifier, so leaving during a load disposes
   it and the late answer is dropped without a console error.
   (Mirzayee Nematullah)
5. Every compile-time value is read in `lib/core/env.dart`, and the release
   is built from `env/prod.json`. (Mirzayee Nematullah)
6. The shelf status is an enum, so an unknown value from the server becomes
   `BadResponseException` instead of a silent wrong label. (Alizada Tamana)
7. The list shows the server's answer: a created item is the object the
   server returned, and a deleted item leaves the list only after the
   server confirmed it. (Alizada Tamana)
8. A book cannot be on the shelf twice; the rule is checked in the notifier
   before any request and has a test. (Alizada Tamana)
9. The form keeps every controller in State, asks before leaving only when
   it is dirty, and returns the saved item through `pop`. (Alizada Tamana)
10. The profile photo is copied out of the picker's temporary file into the
    documents directory, and only its path goes into shared_preferences.
    (Alizada Tamana)

## Pre-release checklist (R44)

| # | Check | Proof |
|---|---|---|
| 1 | [x] `flutter analyze` - 0 issues | output above |
| 2 | [x] `dart format .` - no diff | output above |
| 3 | [x] `flutter test` - all green, offline | output above |
| 4 | [x] `tool/check_layers.sh` prints nothing | screenshot / CI log |
| 5 | [x] `version:` bumped (1.0.1+2) and CHANGELOG entry | `pubspec.yaml`, `CHANGELOG.md` |
| 6 | [x] applicationId is ours: `kz.readingtracker.app` | `android/app/build.gradle.kts` |
| 7 | [x] Release signed with our keystore (SHA-256 `A1:3E:7C:FC:...`) | `docs/keystore_printcert.txt` (written by `tool/release.ps1`) matches `docs/keystore_certificate.txt` |
| 8 | [x] `key.properties` and `*.jks` never in git history | `git log --all -- '*.jks' key.properties` is empty |
| 9 | [x] Built with `--release --split-per-abi --obfuscate --split-debug-info` | command in docs/release.md |
| 10 | [x] Symbols archived for this version | `symbols/1.0.1/` attached to the release |
| 11 | [x] Only the permissions we use; INTERNET in the main manifest | `AndroidManifest.xml` |
| 12 | [x] Our icon, splash and app name | screenshot of the launcher |
| 13 | [x] About shows 1.0.1 (2), release, prod, host | screenshot from the phone |
| 14 | [x] APK installed from the file on a real phone over mobile data | photo / screen recording |
