import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/in_memory_secure_store.dart';

void main() {
  late InMemorySecureStore store;

  setUp(() => store = InMemorySecureStore());

  ApiClient clientFor(
    MockClientHandler handler, {
    Duration timeout = ApiClient.defaultTimeout,
  }) {
    return ApiClient(
      MockClient(handler),
      host: 'example.com',
      secureStore: store,
      timeout: timeout,
    );
  }

  group('ApiClient maps failures', () {
    test('404 -> NotFoundException', () async {
      final client = clientFor((_) async => http.Response('', 404));

      await expectLater(client.get('/books'), throwsA(isA<NotFoundException>()));
    });

    test('500 -> ServerException with the status', () async {
      final client = clientFor((_) async => http.Response('oops', 500));

      await expectLater(
        client.get('/books'),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 500),
        ),
      );
    });

    test('401 -> UnauthorizedException', () async {
      final client = clientFor((_) async => http.Response('', 401));

      await expectLater(
        client.get('/books'),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('400 keeps the message the server sent', () async {
      final client = clientFor(
        (_) async => http.Response('{"message":"Invalid credentials"}', 400),
      );

      await expectLater(
        client.post('/auth/login', body: const {}),
        throwsA(
          isA<ClientRequestException>()
              .having((e) => e.statusCode, 'status', 400)
              .having((e) => e.message, 'message', 'Invalid credentials'),
        ),
      );
    });

    test('SocketException -> NoConnectionException', () async {
      final client = clientFor((_) async {
        throw const SocketException('offline');
      });

      await expectLater(
        client.get('/books'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('ClientException -> NoConnectionException', () async {
      final client = clientFor((_) async {
        throw http.ClientException('connection reset');
      });

      await expectLater(
        client.get('/books'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('a server that never answers -> NoConnectionException', () async {
      final client = clientFor(
        (_) => Completer<http.Response>().future,
        timeout: const Duration(milliseconds: 50),
      );

      await expectLater(
        client.get('/books'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('invalid JSON -> BadResponseException', () async {
      final client = clientFor((_) async => http.Response('<html>', 200));

      await expectLater(
        client.get('/books'),
        throwsA(isA<BadResponseException>()),
      );
    });
  });

  group('ApiClient requests', () {
    test('adds the Bearer token from secure storage', () async {
      await store.writeToken('secret');
      http.Request? sent;

      final client = clientFor((request) async {
        sent = request;
        return http.Response('[]', 200);
      });

      await client.get('/books', authenticated: true);

      expect(sent?.headers['Authorization'], 'Bearer secret');
      expect(sent?.url.scheme, 'https');
    });

    test('no token -> UnauthorizedException, nothing is sent', () async {
      var calls = 0;
      final client = clientFor((_) async {
        calls++;
        return http.Response('[]', 200);
      });

      await expectLater(
        client.get('/books', authenticated: true),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(calls, 0);
    });

    test('POST sends JSON and expects 201', () async {
      http.Request? sent;
      final client = clientFor((request) async {
        sent = request;
        return http.Response('{"id":"1"}', 201);
      });

      final body = await client.post('/books', body: const {'title': 'Emma'});

      expect(body, {'id': '1'});
      expect(sent?.method, 'POST');
      expect(sent?.headers['Content-Type'], startsWith('application/json'));
      expect(sent?.body, '{"title":"Emma"}');
    });

    test('DELETE accepts 204 with an empty body', () async {
      final client = clientFor((_) async => http.Response('', 204));

      expect(await client.delete('/books/1'), isNull);
    });
  });
}
