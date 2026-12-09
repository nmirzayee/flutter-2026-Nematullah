import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/data/fake_open_library_repository.dart';
import 'package:reading_tracker/features/catalogue/data/open_library_repository.dart';
import 'package:reading_tracker/features/catalogue/models/catalogue_book_details_model.dart';
import 'package:reading_tracker/features/catalogue/models/catalogue_search_result.dart';
import 'package:reading_tracker/features/catalogue/state/catalogue_notifier.dart';

/// Answers each search only when the test completes its Completer.
class _ManualRepository implements OpenLibraryRepository {
  final Map<String, Completer<CatalogueSearchResult>> pending = {};

  @override
  Future<CatalogueSearchResult> searchBooks({
    required String query,
    int page = 1,
  }) {
    return (pending[query] = Completer<CatalogueSearchResult>()).future;
  }

  @override
  Future<CatalogueBookDetailsModel> getBookDetails(String workId) {
    throw UnimplementedError();
  }
}

void main() {
  test('data: a search fills the list', () async {
    final notifier = CatalogueNotifier(FakeOpenLibraryRepository());

    await notifier.search('hobbit');

    expect(notifier.isLoading, isFalse);
    expect(notifier.error, isNull);
    expect(notifier.books.single.title, 'The Hobbit');
  });

  test('NoConnection: the list is empty and the error is kept', () async {
    final notifier = CatalogueNotifier(
      FakeOpenLibraryRepository(failWith: const NoConnectionException()),
    );

    await notifier.search('hobbit');

    expect(notifier.books, isEmpty);
    expect(notifier.error, isA<NoConnectionException>());
  });

  test('stale results set the flag and keep the books', () async {
    final repository = _ManualRepository();
    final notifier = CatalogueNotifier(repository);

    final searching = notifier.search('hobbit');
    repository.pending['hobbit']!.complete(
      CatalogueSearchResult(
        books: FakeOpenLibraryRepository.books,
        isStale: true,
        savedAt: DateTime(2026, 12, 6),
      ),
    );
    await searching;

    expect(notifier.isStale, isTrue);
    expect(notifier.savedAt, DateTime(2026, 12, 6));
    expect(notifier.books, hasLength(FakeOpenLibraryRepository.books.length));
  });

  test('an answer to an older search is ignored', () async {
    final repository = _ManualRepository();
    final notifier = CatalogueNotifier(repository);

    final first = notifier.search('old');
    final second = notifier.search('new');

    repository.pending['new']!.complete(
      const CatalogueSearchResult(books: []),
    );
    await second;
    repository.pending['old']!.complete(
      CatalogueSearchResult(books: FakeOpenLibraryRepository.books),
    );
    await first;

    expect(notifier.query, 'new');
    expect(notifier.books, isEmpty);
  });
}
