import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/in_memory_secure_store.dart';
import 'package:reading_tracker/features/collection/data/http_collection_repository.dart';
import 'package:reading_tracker/features/collection/models/reading_item_model.dart';
import 'package:reading_tracker/features/collection/models/reading_status.dart';

void main() {
  final requests = <http.Request>[];
  late http.Response Function(http.Request) respond;

  final itemJson = <String, Object?>{
    'id': '7',
    'openLibraryId': '/works/OL27482W',
    'title': 'The Hobbit',
    'author': 'J. R. R. Tolkien',
    'status': 'reading',
    'pagesRead': 10,
    'totalPages': 300,
    'dateAdded': '2026-12-01T00:00:00.000Z',
  };

  HttpCollectionRepository repository() {
    final client = MockClient((request) async {
      requests.add(request);
      return respond(request);
    });

    return HttpCollectionRepository(
      ApiClient(
        client,
        host: 'demo.mockapi.io',
        secureStore: InMemorySecureStore('token-1'),
      ),
      basePath: '/api/v1',
    );
  }

  setUp(requests.clear);

  test('getAll: GET /api/v1/books with the Bearer header', () async {
    respond = (_) => http.Response(jsonEncode([itemJson]), 200);

    final items = await repository().getAll();

    expect(items.single.id, '7');
    expect(requests.single.method, 'GET');
    expect(requests.single.url.toString(), 'https://demo.mockapi.io/api/v1/books');
    expect(requests.single.headers['Authorization'], 'Bearer token-1');
  });

  test('create: POST with JSON, 201, returns the server item', () async {
    respond = (_) => http.Response(jsonEncode(itemJson), 201);

    final created = await repository().create(
      ReadingItemModel(
        id: '',
        openLibraryId: '/works/OL27482W',
        title: 'The Hobbit',
        author: 'J. R. R. Tolkien',
        status: ReadingStatus.reading,
        pagesRead: 10,
        totalPages: 300,
        dateAdded: DateTime.utc(2026, 12),
      ),
    );

    final sent = jsonDecode(requests.single.body) as Map<String, dynamic>;
    expect(created.id, '7');
    expect(requests.single.method, 'POST');
    expect(requests.single.headers['Content-Type'], startsWith('application/json'));
    expect(sent.containsKey('id'), isFalse);
  });

  test('delete: DELETE /api/v1/books/7 accepts 200', () async {
    respond = (_) => http.Response(jsonEncode(itemJson), 200);

    await repository().delete('7');

    expect(requests.single.method, 'DELETE');
    expect(requests.single.url.path, '/api/v1/books/7');
  });

  test('a bad field -> BadResponseException with resource and field', () async {
    respond = (_) => http.Response(
      jsonEncode([
        {...itemJson, 'pagesRead': 'ten'},
      ]),
      200,
    );

    await expectLater(
      repository().getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(contains('books'), contains('pagesRead')),
        ),
      ),
    );
  });

  test('404 on getById -> NotFoundException', () async {
    respond = (_) => http.Response('"Not found"', 404);

    await expectLater(
      repository().getById('missing'),
      throwsA(isA<NotFoundException>()),
    );
  });
}
