import 'package:flutter/foundation.dart';

/// The only place in lib/ that reads compile-time values (R41).
///
/// Run with a file:  flutter run --dart-define-from-file=env/dev.json
/// Or one value:     flutter run --dart-define=USE_FAKES=true
class Env {
  Env._();

  /// dev, prod or fakes - shown on the About screen.
  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// true: the whole app runs on Fake... repositories, no network.
  static const bool useFakes = bool.fromEnvironment('USE_FAKES');

  /// Host of the CRUD backend that stores the user's shelf (MockAPI).
  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: '6b12d25c346a7b14ea756c1d.mockapi.io',
  );

  /// Path prefix of the MockAPI project, e.g. /api/v1.
  static const String apiBasePath = String.fromEnvironment(
    'API_BASE_PATH',
    defaultValue: '/api/v1',
  );

  /// Public read-only catalogue.
  static const String catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'openlibrary.org',
  );

  /// Login server (dummyjson has a real /auth/login that returns a JWT).
  static const String authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  /// debug, profile or release - the Flutter build mode.
  static String get buildMode {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }
}
