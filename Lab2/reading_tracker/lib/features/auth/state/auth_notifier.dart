import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/auth_repository.dart';

/// Session state. No BuildContext, no Navigator, no SnackBar (R17).
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository);

  final AuthRepository _repository;

  bool _isAuthenticated = false;
  bool _isSigningIn = false;
  ApiException? _error;

  bool get isAuthenticated => _isAuthenticated;
  bool get isSigningIn => _isSigningIn;
  ApiException? get error => _error;

  /// Called by main.dart before runApp: the first screen depends on the
  /// stored token (R28).
  Future<void> initialize() async {
    _isAuthenticated = await _repository.hasSession();
    notifyListeners();
  }

  /// Returns true on success. A second call while one is in flight is
  /// ignored, so a double tap sends one request (R26).
  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    if (_isSigningIn) return false;

    _isSigningIn = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.signIn(username: username, password: password);
      _isAuthenticated = true;
    } on ApiException catch (error) {
      _error = error;
    }

    _isSigningIn = false;
    notifyListeners();

    return _isAuthenticated;
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _isAuthenticated = false;
    _error = null;
    notifyListeners();
  }
}
