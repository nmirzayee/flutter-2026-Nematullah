import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import 'auth_repository.dart';

/// Offline sign-in for USE_FAKES=true. Only the team accounts below are
/// accepted; anything else is refused the way the real server refuses it
/// (400 "Invalid credentials").
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._secureStore, {this.delay = Duration.zero});

  final SecureStore _secureStore;
  final Duration delay;

  /// username -> password. Demo accounts for the defence machine.
  static const Map<String, String> accounts = {
    'nematullah': 'Nematullah2026',
    'tamana': 'Tamana2026',
  };

  @override
  Future<bool> hasSession() async {
    final token = await _secureStore.readToken();

    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    if (accounts[username.toLowerCase()] != password) {
      throw const ClientRequestException(
        statusCode: 400,
        message: 'Invalid credentials',
      );
    }

    await _secureStore.writeToken('fake-token-${username.toLowerCase()}');
  }

  @override
  Future<void> signOut() => _secureStore.deleteToken();
}
