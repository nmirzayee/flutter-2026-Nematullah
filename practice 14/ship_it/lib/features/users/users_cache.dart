import 'users_cache_io.dart'
    if (dart.library.js_interop) 'users_cache_web.dart'
    as platform;

import 'user.dart';

/// Cross-platform cache facade.
/// Native platforms store users.json in the app Documents directory.
/// Flutter Web stores the same JSON representation in browser local storage.
class UsersCache {
  final platform.UsersCache _implementation = platform.UsersCache();

  Future<void> save(List<User> users) => _implementation.save(users);

  Future<List<User>?> load() => _implementation.load();
}
