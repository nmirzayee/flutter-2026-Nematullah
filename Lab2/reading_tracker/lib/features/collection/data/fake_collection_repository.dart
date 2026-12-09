import '../../../core/api/api_exception.dart';
import '../models/reading_item_model.dart';
import '../models/reading_status.dart';
import 'collection_repository.dart';

/// Deterministic in-memory shelf for USE_FAKES=true and tests (R7).
/// Set [failWith] to make every call throw that exception.
class FakeCollectionRepository implements CollectionRepository {
  FakeCollectionRepository({
    List<ReadingItemModel> initialItems = const [],
    this.failWith,
    this.delay = Duration.zero,
  }) : _items = List.of(initialItems);

  /// A shelf with two books, used by the USE_FAKES demo.
  factory FakeCollectionRepository.demo({Duration delay = Duration.zero}) {
    return FakeCollectionRepository(
      delay: delay,
      initialItems: [
        ReadingItemModel(
          id: 'fake-hobbit',
          openLibraryId: '/works/OL27482W',
          title: 'The Hobbit',
          author: 'J. R. R. Tolkien',
          status: ReadingStatus.reading,
          pagesRead: 120,
          totalPages: 310,
          dateAdded: DateTime.utc(2026, 11, 20),
          coverId: 6979861,
          rating: 5,
        ),
        ReadingItemModel(
          id: 'fake-gatsby',
          openLibraryId: '/works/OL468431W',
          title: 'The Great Gatsby',
          author: 'F. Scott Fitzgerald',
          status: ReadingStatus.wantToRead,
          pagesRead: 0,
          totalPages: 180,
          dateAdded: DateTime.utc(2026, 11, 28),
          coverId: 7222246,
        ),
      ],
    );
  }

  final List<ReadingItemModel> _items;

  ApiException? failWith;

  final Duration delay;

  int _nextId = 1;

  /// How many create calls reached the "server" (used by the double-tap test).
  int createCalls = 0;

  Future<void> _pretendNetwork() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final failure = failWith;
    if (failure != null) throw failure;
  }

  @override
  Future<List<ReadingItemModel>> getAll() async {
    await _pretendNetwork();

    return List<ReadingItemModel>.unmodifiable(_items);
  }

  @override
  Future<ReadingItemModel> getById(String id) async {
    await _pretendNetwork();

    for (final item in _items) {
      if (item.id == id) return item;
    }

    throw const NotFoundException();
  }

  @override
  Future<ReadingItemModel> create(ReadingItemModel item) async {
    createCalls++;
    await _pretendNetwork();

    final created = item.copyWith(
      id: 'fake-${_nextId++}',
      createdAt: DateTime.utc(2026, 12, 1),
    );
    _items.add(created);

    return created;
  }

  @override
  Future<ReadingItemModel> update(ReadingItemModel item) async {
    await _pretendNetwork();

    final index = _items.indexWhere((existing) => existing.id == item.id);
    if (index == -1) throw const NotFoundException();

    _items[index] = item;

    return item;
  }

  @override
  Future<void> delete(String id) async {
    await _pretendNetwork();

    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) throw const NotFoundException();

    _items.removeAt(index);
  }
}
