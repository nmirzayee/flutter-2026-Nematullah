import 'secure_store.dart';

/// A SecureStore that keeps the token in memory.
/// Used by tests and by FakeAuthRepository-based widget tests.
class InMemorySecureStore implements SecureStore {
  InMemorySecureStore([this._token]);

  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async {
    _token = token;
  }

  @override
  Future<void> deleteToken() async {
    _token = null;
  }
}
