/// The only place the token lives (R29). Read by ApiClient, written by the
/// auth repository; no screen and no other repository ever sees it (R9).
abstract interface class SecureStore {
  Future<String?> readToken();

  Future<void> writeToken(String token);

  Future<void> deleteToken();
}
