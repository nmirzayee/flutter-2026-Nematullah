import '../models/catalogue_book_details_model.dart';
import '../models/catalogue_search_result.dart';

/// The catalogue resource (R7). Implemented by HttpOpenLibraryRepository
/// (real API + offline cache) and FakeOpenLibraryRepository.
abstract interface class OpenLibraryRepository {
  /// Searches through the API's own `q` parameter (R22).
  Future<CatalogueSearchResult> searchBooks({
    required String query,
    int page = 1,
  });

  Future<CatalogueBookDetailsModel> getBookDetails(String workId);
}
