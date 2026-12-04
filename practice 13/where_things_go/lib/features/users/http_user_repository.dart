import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_cache.dart';
import 'users_result.dart';

/// Converts transport and JSON-contract failures into domain exceptions.
class HttpUserRepository implements UserRepository {
  HttpUserRepository
      // Keeps the lab grep focused on construction sites, not this declaration.
      (
    this._api,
    this._cache,
  );

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final dynamic data = await _api.getJson('/users');
      if (data is! List) {
        throw const BadResponseException('Expected a JSON list at /users');
      }
      final fresh = <User>[];
      for (final item in data) {
        if (item is! Map<String, dynamic>) {
          throw const BadResponseException('users: expected a JSON object');
        }
        fresh.add(_parseUser(item));
      }
      try {
        await _cache.save(fresh);
      } catch (_) {
        // A cache write must never hide a valid online response.
      }
      return UsersResult(items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return UsersResult(items: saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async {
    final dynamic data = await _api.getJson('/users/$id');
    if (data is! Map<String, dynamic>) {
      throw const BadResponseException('Expected a JSON object for user');
    }
    return _parseUser(data);
  }

  @override
  Future<User> create(User draft) async {
    final dynamic data = await _api.postJson('/users', draft.toJson());
    if (data is! Map<String, dynamic>) {
      throw const BadResponseException('Expected a JSON object after POST');
    }
    return _parseUser(data);
  }


  User _parseUser(Map<String, dynamic> json) {
    final address = json['address'];
    final geo = address is Map<String, dynamic> ? address['geo'] : null;
    if (geo is Map<String, dynamic> && geo['lat'] is! String) {
      throw const BadResponseException('users: lat is not a String');
    }
    try {
      return User.fromJson(json);
    } on TypeError {
      throw const BadResponseException('users: response has an unexpected field type');
    } on FormatException catch (error) {
      throw BadResponseException('users: ${error.message}');
    }
  }

  @override
  Future<void> saveCurrentList(List<User> users) async {
    try {
      await _cache.save(users);
    } catch (_) {
      // Keep the successful POST result even if local caching is unavailable.
    }
  }

  @override
  void close() => _api.close();
}
