import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'user.dart';

class UsersCache {
  Future<File> _cacheFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/users.json');
  }

  Future<void> save(List<User> users) async {
    final file = await _cacheFile();
    final jsonText = jsonEncode([for (final user in users) user.toJson()]);
    await file.writeAsString(jsonText, flush: true);
  }

  Future<List<User>?> load() async {
    final file = await _cacheFile();
    if (!await file.exists()) return null;
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List) {
      throw const FormatException('Cached users file is not a JSON list.');
    }
    return decoded
        .map((item) => User.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
