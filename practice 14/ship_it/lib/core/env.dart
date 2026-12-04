// lib/core/env.dart — the only file that knows the variable names.
//
// Values are baked in at build time with --dart-define or
// --dart-define-from-file=env/<name>.json. Nobody else calls fromEnvironment.
abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'jsonplaceholder.typicode.com',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');

  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
