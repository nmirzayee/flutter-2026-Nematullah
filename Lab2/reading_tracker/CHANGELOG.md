# Changelog

Each entry matches a GitHub Release with the arm64 APK attached (R4, R44).

## 1.0.1 (build 2) - 2026-12-07

- Added an offline cache for catalogue searches in the documents directory,
  with a stale banner that says how old the cache is.
- Added a real sign-in through dummyjson `/auth/login`; the server's error is
  shown on the login screen.
- Moved every compile-time value into `lib/core/env.dart` and `env/*.json`.
- Added a shelf status filter (ChoiceChips) and a guard against adding the
  same book twice.
- Fixed the MockAPI path (`/api/v1/books`) and a controller leak in the date
  field of the form.
- Added an adaptive icon, an Android 12 splash and release signing.
- Team demo accounts for the offline (fakes) sign-in.
- Migrated from `package:flutter/material.dart` to the standalone
  `material_ui` package (deprecated after Flutter 3.47).
- The profile photo now works on the web (stored as a data: URL).

## 1.0.0 (build 1) - 2026-12-07

- First release: Open Library catalogue (search, details), a shelf on
  MockAPI with create / edit / delete, settings (dark mode, default filter,
  profile photo), About screen.
