import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/in_memory_secure_store.dart';
import 'package:reading_tracker/features/catalogue/data/http_open_library_repository.dart';
import 'package:reading_tracker/features/catalogue/data/memory_catalogue_cache.dart';

const _searchBody = '''
{"numFound": 1, "docs": [
  {"key": "/works/OL27482W", "title": "The Hobbit",
   "author_name": ["J. R. R. Tolkien"], "cover_i": 6979861,
   "first_publish_year": 1937, "edition_count": 400}
]}''';

void main() {
  late bool online;
  late Uri? lastUrl;
  late MemoryCatalogueCache cache;
  late HttpOpenLibraryRepository repository;
  final savedAt = DateTime(2026, 12, 6, 9);

  setUp(() {
    online = true;
    lastUrl = null;
    cache = MemoryCatalogueCache();

    final client = MockClient((request) async {
      lastUrl = request.url;
      if (!online) throw const SocketException('offline');
      return http.Response(_searchBody, 200);
    });

    repository = HttpOpenLibraryRepository(
      ApiClient(client, host: 'openlibrary.org', secureStore: InMemorySecureStore()),
      cache,
      clock: () => savedAt,
    );
  });

  test('searches through the API query parameter', () async {
    final result = await repository.searchBooks(query: 'hobbit');

    expect(lastUrl?.path, '/search.json');
    expect(lastUrl?.queryParameters['q'], 'hobbit');
    expect(result.books.single.title, 'The Hobbit');
    expect(result.isStale, isFalse);
  });

  test('offline with a cache -> the last good list with a flag', () async {
    await repository.searchBooks(query: 'hobbit');
    online = false;

    final result = await repository.searchBooks(query: 'hobbit');

    expect(result.isStale, isTrue);
    expect(result.savedAt, savedAt);
    expect(result.books.single.title, 'The Hobbit');
  });

  test('offline without a cache -> NoConnectionException', () async {
    online = false;

    await expectLater(
      repository.searchBooks(query: 'hobbit'),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('a bad field -> BadResponseException naming resource and field', () async {
    final broken = HttpOpenLibraryRepository(
      ApiClient(
        MockClient(
          (_) async => http.Response(
            '{"docs": [{"key": "/works/1", "title": 42}]}',
            200,
          ),
        ),
        host: 'openlibrary.org',
        secureStore: InMemorySecureStore(),
      ),
      cache,
    );

    await expectLater(
      broken.searchBooks(query: 'x'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(contains('catalogue'), contains('title')),
        ),
      ),
    );
  });
}
