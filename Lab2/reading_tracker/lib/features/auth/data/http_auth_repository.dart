import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import 'auth_repository.dart';

/// Real sign-in against https://dummyjson.com/auth/login, which returns a
/// JWT in `accessToken` (200) or {"message": "Invalid credentials"} (400).
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._apiClient, this._secureStore);

  final ApiClient _apiClient;
  final SecureStore _secureStore;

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
    final response = await _apiClient.post(
      '/auth/login',
      body: {'username': username, 'password': password, 'expiresInMins': 60},
      expected: const {200, 201},
    );

    final token = response is Map ? response['accessToken'] : null;

    if (token is! String || token.isEmpty) {
      throw const BadResponseException('auth/login: Invalid field: accessToken');
    }

    await _secureStore.writeToken(token);
  }

  @override
  Future<void> signOut() => _secureStore.deleteToken();
}
