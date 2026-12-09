
# Package Review — Reading Tracker

This document reviews the packages used by Reading Tracker.
Versions refer to the constraints in `pubspec.yaml`.
Release dates refer to the published versions on pub.dev.

## Production dependencies

### 1. cupertino_icons — ^1.0.8
- **Publisher:** Flutter team (flutter.dev).
- **Release:** Version 1.0.8; see pub.dev version history.
- **Platforms:** Android, iOS, Linux, macOS, Web and Windows.
- **Points:** Provides Apple-style icons for Cupertino widgets; lightweight and easy to use.
- **Dependencies:** Flutter SDK.
- **Project use:** Not used by our code (kept from the template).
- **Verdict:** Could be removed; kept so pubspec.lock stays unchanged. Remove it if the team prefers fewer packages.

### 2. http — ^1.6.0
- **Publisher:** Dart team (dart.dev).
- **Release:** Version 1.6.0; published approximately 12 months ago.
- **Platforms:** Android, iOS, Linux, macOS, Web and Windows.
- **Points:** Provides a Future-based HTTP client for GET, POST, PUT and DELETE requests; supports injectable clients for testing.
- **Dependencies:** async, http_parser, meta and web.
- **Project use:** Used only by `core/api/api_client.dart` (and tests via `http/testing.dart` MockClient) to talk to Open Library, MockAPI and dummyjson.
- **Verdict:** Keep - the official Dart client, small, and MockClient makes every error path testable offline.

### 3. provider — ^6.1.5+1
- **Publisher:** dash-overflow.net.
- **Release:** 19 August 2025.
- **Platforms:** Android, iOS, Linux, macOS, Web and Windows.
- **Points:** Simplifies dependency injection and reactive state management; integrates with Flutter widgets.
- **Dependencies:** collection, flutter and nested.
- **Project use:** Provides one ChangeNotifier per feature to the widget tree; `watch` in build, `read` in callbacks, `select` on the badge and the theme.
- **Verdict:** Keep - the state approach taught in the course, with no code generation.

### 4. flutter_secure_storage — ^11.2.0
- **Publisher:** steenbakker.dev.
- **Release:** 16 September 2026.
- **Platforms:** Android, iOS, Linux, macOS, Web and Windows.
- **Points:** Stores sensitive values using platform-specific secure storage and encryption; suitable for authentication tokens.
- **Dependencies:** Flutter SDK and platform-specific secure-storage implementations.
- **Project use:** Holds the sign-in token (Keystore / Keychain); written by the auth repository, read only by ApiClient, deleted on sign out.
- **Verdict:** Keep - the only correct place for a token on the device.

### 5. shared_preferences — ^2.5.6
- **Publisher:** Flutter team (flutter.dev).
- **Release:** Version 2.5.6; published approximately 59 days ago.
- **Platforms:** Android, iOS, Linux, macOS, Web and Windows.
- **Points:** Provides simple persistent key-value storage; easy to use for non-sensitive settings.
- **Dependencies:** Flutter SDK and platform-specific shared-preferences implementations.
- **Project use:** Persists dark mode, the default shelf filter and the profile photo **path**; read before runApp.
- **Verdict:** Keep - right for small non-secret values; not for the token, not for files.

### 6. path_provider — ^2.1.6
- **Publisher:** Flutter team (flutter.dev).
- **Release:** Version 2.1.6; published approximately 5 months ago.
- **Platforms:** Android, iOS, Linux, macOS and Windows.
- **Points:** Provides access to application directories and temporary storage locations.
- **Dependencies:** Flutter SDK and platform-specific path-provider implementations.
- **Project use:** `getApplicationDocumentsDirectory()` for the offline catalogue cache and the copied profile photo (never the temporary directory).
- **Verdict:** Keep - the standard way to find a directory that survives restarts.

### 7. image_picker — ^1.2.4
- **Publisher:** Flutter team (flutter.dev).
- **Release:** Version 1.2.4; published approximately 59 days ago.
- **Platforms:** Android, iOS, Linux, macOS, Web and Windows.
- **Points:** Provides a convenient way to select images from a device or browser; returns XFile objects.
- **Dependencies:** Flutter SDK and platform-specific image-picker implementations.
- **Project use:** Takes a profile photo with the camera or picks one from the gallery (system photo picker, no storage permission).
- **Verdict:** Keep - official plugin; returns null on Cancel, which we handle.

### 8. permission_handler — ^13.0.2
- **Publisher:** Baseflow (baseflow.com).
- **Release:** Version 13.0.2; published approximately 3 months ago.
- **Platforms:** Android, iOS, Web and Windows.
- **Points:** Checks and requests runtime permissions and can open application settings; platform-specific behavior must be handled.
- **Dependencies:** Flutter SDK, meta and platform-specific permission-handler implementations.
- **Project use:** Camera permission flow at the tap: granted / denied / permanently denied (our dialog -> `openAppSettings()`) / restricted.
- **Verdict:** Keep - one API for Android and iOS statuses; needs the Podfile macro on iOS.

### 9. url_launcher — ^6.3.3
- **Publisher:** Flutter team (flutter.dev).
- **Release:** Version 6.3.3; published approximately 2 months ago.
- **Platforms:** Android, iOS, Linux, macOS, Web and Windows.
- **Points:** Opens external URLs and supports HTTPS, email, telephone and other platform-supported schemes.
- **Dependencies:** Flutter SDK and platform-specific URL-launcher implementations.
- **Project use:** Opens the Open Library page (https:) from the detail screen and mailto: / tel: from About; the returned bool is checked.
- **Verdict:** Keep - official plugin.

### 10. package_info_plus — ^10.2.2
- **Publisher:** Flutter Community (fluttercommunity.dev).
- **Release:** Version 10.2.2; published approximately 2 months ago.
- **Platforms:** Android, iOS, Linux, macOS, Web and Windows.
- **Points:** Retrieves application metadata such as version and build number.
- **Dependencies:** clock, ffi, flutter, flutter_web_plugins, http, meta, package_info_plus_platform_interface, path, web and win32.
- **Project use:** Shows `version (build number)` on the About screen.
- **Verdict:** Keep - the version comes from the installed APK, so About can never disagree with pubspec.

### material_ui — ^1.11.0
- **Publisher:** Flutter team (flutter.dev).
- **Release:** 1.x, published with Flutter 3.47 (2026); see pub.dev version history.
- **Platforms:** Android, iOS, Linux, macOS, Web and Windows.
- **Points:** The Material 3 widgets that used to be `package:flutter/material.dart`, now a standalone package with its own release cycle.
- **Dependencies:** collection, cupertino_ui, flutter, flutter_localizations, intl, material_color_utilities, vector_math.
- **Project use:** Every screen and widget imports `package:material_ui/material_ui.dart`.
- **Verdict:** Keep - the old import is deprecated after Flutter 3.47 and `flutter analyze` flags it.

## Development dependencies

### 11. flutter_lints — ^6.0.0
- **Publisher:** Flutter team (flutter.dev).
- **Release:** Version 6.0.0; published approximately 18 months ago.
- **Platforms:** Android, iOS, Linux, macOS, Web and Windows.
- **Points:** Provides recommended Dart and Flutter lint rules; improves code quality and consistency.
- **Dependencies:** lints.
- **Project use:** Lint rules for `flutter analyze`, plus `avoid_print` and `unawaited_futures` in analysis_options.yaml.
- **Verdict:** Keep - required by R37.

## Flutter SDK dependencies

- **flutter:** Provides the Flutter framework, Material widgets, rendering and application runtime.
- **flutter_test:** Provides the testing framework used for unit and widget tests.

## Review conclusion

The project uses packages for networking, state management, secure storage, local preferences, image selection, permissions, external links, application metadata and code quality. The dependencies are separated into production and development requirements. Package versions are controlled through `pubspec.yaml`, while `pubspec.lock` records the resolved versions used by the project.
