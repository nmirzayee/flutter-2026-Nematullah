# Lab 2 requirements - where each one lives

✅ done in code · 📝 template is ready, you fill it in · 👤 only you can do it

| R | Status | Where / what to do |
|---|---|---|
| R1 | 📝 | `TEAM.md` - names and commit emails filled in; check the GitHub logins |
| R2 | 👤 | every change through a PR the partner reviews - step by step in `docs/git_workflow.md` |
| R3 | 👤 | `git shortlog -sn` ≥ 35 % each; commit messages name the change |
| R4 | 📝 | `CHANGELOG.md` has 1.0.0 and 1.0.1; set the dates when you publish the releases |
| R5 | ✅ | `lib/core/api/api_client.dart` |
| R6 | ✅ | `lib/core/api/api_exception.dart` (6 subclasses); exhaustive switches in every screen |
| R7 | ✅ | `features/*/data/` - interface + Http... + Fake... (`failWith` makes it fail) |
| R8 | ✅ | `HttpCollectionRepository` -> `/api/v1/books`; backend named in TEAM.md |
| R9 | ✅ | the token is read only in `ApiClient._send`, written only by the auth repository |
| R10 | ✅ | `tool/check_layers.sh` prints nothing |
| R11 | ✅ | `ApiClient._log` - `kDebugMode` only, no token |
| R12 | ✅ | `BookDetailsNotifier` is per-route, and it ignores answers after dispose |
| R13-R16 | ✅ | `features/*/models/`; progress / pagesLeft getters |
| R17-R20 | ✅ | `features/*/state/`; `select` in `CollectionCountBadge`, `AddToShelfButton`, `ProfileHeader`, `main.dart` |
| R21-R28 | ✅ | `core/widgets/` (four states), screens, `ItemFormScreen`, `CatalogueResults` (grid at 600) |
| R29-R32 | ✅ | secure storage, `FileCatalogueCache`, `camera_permission.dart`, `FileProfilePhotoStore` |
| R33 | ✅/👤 | `docs/packages.md`; commit `pubspec.lock` |
| R34 | ✅ | one class per file, build() ≤ 60 lines, test/ mirrors lib/ |
| R35-R36 | ✅ | 84 tests in `test/`; `tool\check.ps1` saves the run in `docs/checks/flutter_test.txt` |
| R37 | 👤 | run `tool\check.ps1` - it formats, analyzes, tests and saves the outputs in `docs/checks/` (README links them) |
| R38 | 📝 | `docs/trace.md` - plant the crash, paste YOUR trace |
| R39 | ✅ | `kz.readingtracker.app`, version 1.0.1+2 |
| R40 | ✅/👤 | keystore generated (`android/app/upload-keystore.jks` + `android/key.properties`, both gitignored); after building, save `keytool -printcert -jarfile <apk>` as `docs/keystore_printcert.txt` |
| R41 | ✅ | `lib/core/env.dart`, `env/prod.json`, About screen |
| R42 | ✅ | adaptive icon, Android 12 splash, "Reading Tracker", INTERNET + CAMERA only, iOS usage strings |
| R43-R44 | 👤 | `tool\release.ps1 -Version 1.0.0 -Build 1` then `-Version 1.0.1 -Build 2` (add `-Publish` for GitHub Releases); install the APK on a phone over mobile data; tick the README checklist |
| R45 | 📝 | README - add two screenshots |

Postman screenshots: see `docs/postman/README.md`.
