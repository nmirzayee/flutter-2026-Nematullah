import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? token}) : _token = token;

  final SecureStore _store;
  String? _token;
  bool busy = false;
  String? error;

  bool get signedIn => _token != null && _token!.isNotEmpty;

  Future<void> login(String email, String password) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      if (!email.contains('@') || password.length < 8) {
        error = 'Use a valid email and a password of at least 8 characters.';
        return;
      }
      await Future<void>.delayed(const Duration(seconds: 1));
      // Classroom fake login only; this is not production authentication.
      final token = 'tok_${email.hashCode}';
      await _store.saveToken(token);
      _token = token;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }
}
