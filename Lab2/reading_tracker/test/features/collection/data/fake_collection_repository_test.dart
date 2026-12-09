import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/collection/data/fake_collection_repository.dart';
import 'package:reading_tracker/features/collection/models/reading_item_model.dart';
import 'package:reading_tracker/features/collection/models/reading_status.dart';

void main() {
  late FakeCollectionRepository repository;

  final book = ReadingItemModel(
    id: '',
    openLibraryId: '/works/OL82563W',
    title: 'Harry Potter',
    author: 'J. K. Rowling',
    status: ReadingStatus.reading,
    pagesRead: 100,
    totalPages: 350,
    dateAdded: DateTime.utc(2026, 12, 4),
  );

  setUp(() => repository = FakeCollectionRepository());

  test('create gives a deterministic id; getById finds it', () async {
    final created = await repository.create(book);

    expect(created.id, 'fake-1');
    expect((await repository.getById('fake-1')).title, 'Harry Potter');
  });

  test('update replaces the stored item', () async {
    final created = await repository.create(book);
    await repository.update(created.copyWith(pagesRead: 200));

    expect((await repository.getById(created.id)).pagesRead, 200);
  });

  test('delete removes it; a missing id is NotFound', () async {
    final created = await repository.create(book);
    await repository.delete(created.id);

    expect(await repository.getAll(), isEmpty);
    await expectLater(
      repository.delete(created.id),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('fails on demand', () async {
    repository.failWith = const NoConnectionException();

    await expectLater(
      repository.getAll(),
      throwsA(isA<NoConnectionException>()),
    );
  });
}
