# Practice 12 — Survive a Restart

Standalone Flutter implementation of all five levels in the uploaded practice.

## Run it

1. Create a Flutter platform scaffold in this folder if it does not already have one:
   `flutter create .`
2. Keep the supplied `lib/main.dart` and `pubspec.yaml`.
3. Re-apply the supplied Android manifest and merge the iOS keys from
   `ios/Runner/Info.plist.additions` into the generated `ios/Runner/Info.plist`.
4. Run:

```bash
flutter pub get
dart format .
flutter analyze
flutter run
```

Demo credentials: `student@example.com` / `password123`.

The demo user API is JSONPlaceholder. It is read-only and is not a persistent custom
backend; the lab demonstrates client-side persistence and offline caching.
See `NOTES.md` for package evaluation, testing, and defence answers.
