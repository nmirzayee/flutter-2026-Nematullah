import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/in_memory_secure_store.dart';
import 'package:reading_tracker/features/auth/data/auth_repository.dart';
import 'package:reading_tracker/features/auth/data/fake_auth_repository.dart';
import 'package:reading_tracker/features/auth/state/auth_notifier.dart';

class _OfflineAuthRepository implements AuthRepository {
  @override
  Future<bool> hasSession() async => false;

  @override
  Future<void> signIn({required String username, required String password}) {
    throw const NoConnectionException();
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  late InMemorySecureStore store;
  late AuthNotifier auth;

  setUp(() {
    store = InMemorySecureStore();
    auth = AuthNotifier(FakeAuthRepository(store));
  });

  test('sign in writes a token; the notifier never holds it', () async {
    final ok = await auth.signIn(
      username: 'nematullah',
      password: 'Nematullah2026',
    );

    expect(ok, isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(await store.readToken(), isNotNull);
  });

  test('a refused sign-in keeps the server error', () async {
    final ok = await auth.signIn(
      username: 'tamana',
      password: 'not-her-password',
    );

    expect(ok, isFalse);
    expect(auth.isAuthenticated, isFalse);
    expect(
      auth.error,
      isA<ClientRequestException>().having(
        (e) => e.message,
        'message',
        'Invalid credentials',
      ),
    );
  });

  test('sign out deletes the token; initialize sees no session', () async {
    await auth.signIn(username: 'tamana', password: 'Tamana2026');
    await auth.signOut();
    await auth.initialize();

    expect(await store.readToken(), isNull);
    expect(auth.isAuthenticated, isFalse);
  });

  test('NoConnection: not signed in, the error is kept', () async {
    final offline = AuthNotifier(_OfflineAuthRepository());

    expect(await offline.signIn(username: 'emilys', password: 'x'), isFalse);
    expect(offline.error, isA<NoConnectionException>());
    expect(offline.isSigningIn, isFalse);
  });
}
