import 'catalogue_book_model.dart';

/// What the catalogue repository returns: the books, and whether they came
/// from the offline cache (R30).
class CatalogueSearchResult {
  const CatalogueSearchResult({
    required this.books,
    this.isStale = false,
    this.savedAt,
  });

  final List<CatalogueBookModel> books;

  /// true when the network failed and the list is the last good copy.
  final bool isStale;

  /// When the cached copy was written; null for fresh results.
  final DateTime? savedAt;
}
