import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'user.dart';

/// Browser implementation: localStorage via shared_preferences.
class UsersCache {
  static const _key = 'cachedUsersJson';
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<void> save(List<User> users) async {
    final jsonText = jsonEncode([for (final user in users) user.toJson()]);
    await _prefs.setString(_key, jsonText);
  }

  Future<List<User>?> load() async {
    final jsonText = await _prefs.getString(_key);
    if (jsonText == null) return null;
    final decoded = jsonDecode(jsonText);
    if (decoded is! List) {
      throw const FormatException('Cached users value is not a JSON list.');
    }
    return decoded
        .map((item) => User.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
