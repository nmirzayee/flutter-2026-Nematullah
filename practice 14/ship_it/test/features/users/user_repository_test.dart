import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/http_user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

class _TestSecureStore implements SecureStore {
  @override
  Future<void> clear() async {}

  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> saveToken(String token) async {}
}

HttpUserRepository _repository(
  Future<http.Response> Function(http.Request) handler,
) {
  final client = MockClient(handler);
  final api = ApiClient(client, _TestSecureStore(), host: 'example.test');
  return HttpUserRepository(api, UsersCache());
}

void main() {
  test('404 maps to NotFoundException', () async {
    final repository = _repository(
      (_) async => http.Response('{"error":"gone"}', 404),
    );
    await expectLater(
      repository.getById(99),
      throwsA(isA<NotFoundException>()),
    );
    repository.close();
  });

  test('500 maps to ServerException', () async {
    final repository = _repository(
      (_) async => http.Response('server error', 500),
    );
    await expectLater(repository.getById(99), throwsA(isA<ServerException>()));
    repository.close();
  });

  test('SocketException maps to NoConnectionException', () async {
    final repository = _repository(
      (_) async => throw const SocketException('down'),
    );
    await expectLater(
      repository.getById(99),
      throwsA(isA<NoConnectionException>()),
    );
    repository.close();
  });

  test(
    'numeric geo.lat maps to BadResponseException at repository boundary',
    () async {
      const malformedUser = '''{
      "id": 1, "name": "Leanne Graham", "username": "Bret",
      "email": "leanne@example.com", "phone": "1-770-736-8031",
      "website": "hildegard.org",
      "address": {"street": "Kulas Light", "suite": "Apt. 556",
        "city": "Gwenborough", "zipcode": "92998-3874",
        "geo": {"lat": -37.3159, "lng": "81.1496"}},
      "company": {"name": "Romaguera-Crona", "catchPhrase": "Example"}
    }''';
      final repository = _repository(
        (_) async => http.Response('[$malformedUser]', 200),
      );

      await expectLater(
        repository.getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.detail,
            'detail',
            'users: lat is not a String',
          ),
        ),
      );
      repository.close();
    },
  );
}
