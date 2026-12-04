# Users API — Practice 11 + Practice 12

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
flutter test: NOT RUN (Flutter SDK unavailable in preparation environment; 9 tests are included)
tool/check_layers.sh: PASS (exit 0; no output)
```
