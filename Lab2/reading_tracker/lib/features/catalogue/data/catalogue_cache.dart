import '../models/catalogue_book_model.dart';
import '../models/catalogue_search_result.dart';

/// Keeps the last good catalogue list per query (R30).
abstract interface class CatalogueCache {
  Future<void> save(
    String query,
    List<CatalogueBookModel> books,
    DateTime savedAt,
  );

  /// The cached list as a stale result, or null when nothing is cached.
  Future<CatalogueSearchResult?> load(String query);
}
