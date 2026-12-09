import '../models/reading_item_model.dart';

/// The collection resource: full CRUD (R7, R8).
abstract interface class CollectionRepository {
  Future<List<ReadingItemModel>> getAll();

  Future<ReadingItemModel> getById(String id);

  /// Returns the item as the server created it (with its id).
  Future<ReadingItemModel> create(ReadingItemModel item);

  /// Returns the item as the server stored it.
  Future<ReadingItemModel> update(ReadingItemModel item);

  Future<void> delete(String id);
}
