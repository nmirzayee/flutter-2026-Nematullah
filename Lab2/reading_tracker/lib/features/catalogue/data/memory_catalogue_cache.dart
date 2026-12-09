import '../models/catalogue_book_model.dart';
import '../models/catalogue_search_result.dart';
import 'catalogue_cache.dart';

/// In-memory cache: used by tests and on the web, where there is no
/// documents directory.
class MemoryCatalogueCache implements CatalogueCache {
  final Map<String, CatalogueSearchResult> _entries = {};

  String _key(String query) => query.trim().toLowerCase();

  @override
  Future<void> save(
    String query,
    List<CatalogueBookModel> books,
    DateTime savedAt,
  ) async {
    _entries[_key(query)] = CatalogueSearchResult(
      books: List<CatalogueBookModel>.unmodifiable(books),
      isStale: true,
      savedAt: savedAt,
    );
  }

  @override
  Future<CatalogueSearchResult?> load(String query) async {
    return _entries[_key(query)];
  }
}
