import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/catalogue_book_details_model.dart';
import '../models/catalogue_book_model.dart';
import '../models/catalogue_search_result.dart';
import 'catalogue_cache.dart';
import 'open_library_repository.dart';

/// Open Library over HTTP, with the last good list cached on disk (R30).
class HttpOpenLibraryRepository implements OpenLibraryRepository {
  HttpOpenLibraryRepository(
    this._apiClient,
    this._cache, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ApiClient _apiClient;
  final CatalogueCache _cache;
  final DateTime Function() _clock;

  static const int pageSize = 20;

  static const String _fields =
      'key,title,author_name,cover_i,first_publish_year,edition_count';

  @override
  Future<CatalogueSearchResult> searchBooks({
    required String query,
    int page = 1,
  }) async {
    try {
      final response = await _apiClient.get(
        '/search.json',
        queryParameters: {
          'q': query,
          'page': '$page',
          'limit': '$pageSize',
          'fields': _fields,
        },
      );

      final books = _parseSearch(response);
      await _cache.save(query, books, _clock());

      return CatalogueSearchResult(books: books);
    } on NoConnectionException {
      // Offline: return the last good copy with a flag, or fail honestly.
      final cached = await _cache.load(query);
      if (cached == null) rethrow;

      return cached;
    }
  }

  List<CatalogueBookModel> _parseSearch(Object? response) {
    try {
      if (response is! Map) {
        throw const FormatException('expected an object');
      }

      final documents = response['docs'];

      if (documents is! List) {
        throw const FormatException('Invalid field: docs');
      }

      final books = <CatalogueBookModel>[];

      for (final document in documents) {
        if (document is! Map) {
          throw const FormatException('Invalid field: docs[]');
        }

        books.add(
          CatalogueBookModel.fromJson(Map<String, dynamic>.from(document)),
        );
      }

      return List<CatalogueBookModel>.unmodifiable(books);
    } on FormatException catch (error) {
      // R15: the resource and the field are in the message.
      throw BadResponseException('catalogue search: ${error.message}');
    }
  }

  @override
  Future<CatalogueBookDetailsModel> getBookDetails(String workId) async {
    final id = workId.replaceFirst('/works/', '');
    final response = await _apiClient.get('/works/$id.json');

    try {
      if (response is! Map) {
        throw const FormatException('expected an object');
      }

      return CatalogueBookDetailsModel.fromJson(
        Map<String, dynamic>.from(response),
      );
    } on FormatException catch (error) {
      throw BadResponseException('catalogue work $id: ${error.message}');
    }
  }
}
