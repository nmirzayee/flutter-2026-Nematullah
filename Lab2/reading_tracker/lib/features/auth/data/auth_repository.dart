/// Signing in and out. The repository writes the token into SecureStore and
/// never returns it, so no screen and no notifier ever holds it (R9, R29).
abstract interface class AuthRepository {
  Future<bool> hasSession();

  /// Throws an ApiException when the server refuses the credentials.
  Future<void> signIn({required String username, required String password});

  Future<void> signOut();
}
