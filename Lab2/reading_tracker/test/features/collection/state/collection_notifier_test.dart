import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/collection/data/fake_collection_repository.dart';
import 'package:reading_tracker/features/collection/models/reading_item_model.dart';
import 'package:reading_tracker/features/collection/models/reading_status.dart';
import 'package:reading_tracker/features/collection/state/collection_notifier.dart';

ReadingItemModel _item(String id, String title, ReadingStatus status) {
  return ReadingItemModel(
    id: id,
    openLibraryId: '/works/$id',
    title: title,
    author: 'Author',
    status: status,
    pagesRead: 0,
    totalPages: 100,
    dateAdded: DateTime.utc(2026, 12),
  );
}

void main() {
  late FakeCollectionRepository repository;
  late CollectionNotifier notifier;

  setUp(() {
    repository = FakeCollectionRepository(
      initialItems: [
        _item('b', 'Zebra', ReadingStatus.reading),
        _item('a', 'apple', ReadingStatus.completed),
      ],
    );
    notifier = CollectionNotifier(repository);
  });

  test('data: loadBooks fills the list', () async {
    await notifier.loadBooks();

    expect(notifier.hasLoaded, isTrue);
    expect(notifier.bookCount, 2);
    expect(notifier.error, isNull);
  });

  test('NoConnection: the error is kept and the list stays empty', () async {
    repository.failWith = const NoConnectionException();

    await notifier.loadBooks();

    expect(notifier.items, isEmpty);
    expect(notifier.error, isA<NoConnectionException>());
  });

  test('visibleItems sorts by title without touching the server order', () async {
    await notifier.loadBooks();

    expect(notifier.visibleItems.map((i) => i.title), ['apple', 'Zebra']);
    expect(notifier.items.map((i) => i.title), ['Zebra', 'apple']);
  });

  test('the status filter keeps only matching items', () async {
    await notifier.loadBooks();

    notifier.setStatusFilter(ReadingStatus.reading);

    expect(notifier.visibleItems.single.title, 'Zebra');
  });

  test('a book cannot be added twice - no second request', () async {
    await notifier.loadBooks();

    final again = await notifier.addBook(
      _item('', 'Zebra', ReadingStatus.wantToRead).copyWith(
        openLibraryId: '/works/b',
      ),
    );

    expect(again, isNull);
    expect(repository.createCalls, 0);
    expect(notifier.bookCount, 2);
  });

  test('a double tap on Save sends one create request', () async {
    final newBook = _item('', 'New', ReadingStatus.wantToRead);

    final results = await Future.wait([
      notifier.addBook(newBook),
      notifier.addBook(newBook),
    ]);

    expect(repository.createCalls, 1);
    expect(results.whereType<ReadingItemModel>(), hasLength(1));
  });

  test('create adds the item the server returned (with its id)', () async {
    final created = await notifier.addBook(
      _item('', 'New', ReadingStatus.wantToRead),
    );

    expect(created?.id, 'fake-1');
    expect(notifier.items.last.id, 'fake-1');
  });

  test('delete: the item leaves only after the server agreed', () async {
    await notifier.loadBooks();
    repository.failWith = const ServerException(statusCode: 500, message: 'x');

    final deleted = await notifier.deleteBook('a');

    expect(deleted, isFalse);
    expect(notifier.bookCount, 2);
    expect(notifier.actionError, isA<ServerException>());

    repository.failWith = null;
    expect(await notifier.deleteBook('a'), isTrue);
    expect(notifier.bookCount, 1);
  });
}
