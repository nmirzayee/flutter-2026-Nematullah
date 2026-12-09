import '../../../core/api/api_exception.dart';
import '../models/book_description_model.dart';
import '../models/catalogue_book_details_model.dart';
import '../models/catalogue_book_model.dart';
import '../models/catalogue_search_result.dart';
import 'open_library_repository.dart';

/// Deterministic catalogue for USE_FAKES=true and for tests (R7).
/// Set [failWith] to make every call throw that exception.
class FakeOpenLibraryRepository implements OpenLibraryRepository {
  FakeOpenLibraryRepository({this.failWith, this.delay = Duration.zero});

  ApiException? failWith;

  /// A small delay in the demo so the loading state is visible.
  final Duration delay;

  int searchCalls = 0;

  static const List<CatalogueBookModel> books = [
    CatalogueBookModel(
      id: '/works/OL82563W',
      title: "Harry Potter and the Philosopher's Stone",
      authors: ['J. K. Rowling'],
      coverId: 10521270,
      firstPublishYear: 1997,
      editionCount: 350,
    ),
    CatalogueBookModel(
      id: '/works/OL27482W',
      title: 'The Hobbit',
      authors: ['J. R. R. Tolkien'],
      coverId: 6979861,
      firstPublishYear: 1937,
      editionCount: 400,
    ),
    CatalogueBookModel(
      id: '/works/OL468431W',
      title: 'The Great Gatsby',
      authors: ['F. Scott Fitzgerald'],
      coverId: 7222246,
      firstPublishYear: 1925,
      editionCount: 600,
    ),
    CatalogueBookModel(
      id: '/works/OL1168083W',
      title: 'Nineteen Eighty-Four',
      authors: ['George Orwell'],
      coverId: 9267242,
      firstPublishYear: 1949,
      editionCount: 300,
    ),
  ];

  static const Map<String, CatalogueBookDetailsModel> _details = {
    'OL82563W': CatalogueBookDetailsModel(
      title: "Harry Potter and the Philosopher's Stone",
      description: BookDescriptionModel(
        value: 'A boy learns on his eleventh birthday that he is a wizard.',
      ),
      subjects: ['Fantasy', 'Magic', 'Schools'],
    ),
    'OL27482W': CatalogueBookDetailsModel(
      title: 'The Hobbit',
      description: BookDescriptionModel(
        value: 'Bilbo Baggins joins thirteen dwarves on a quest for treasure.',
      ),
      subjects: ['Fantasy', 'Adventure', 'Dragons'],
    ),
    'OL468431W': CatalogueBookDetailsModel(
      title: 'The Great Gatsby',
      description: BookDescriptionModel(
        value: 'Wealth, love and the American Dream in the 1920s.',
      ),
      subjects: ['Fiction', 'Classics'],
    ),
    'OL1168083W': CatalogueBookDetailsModel(
      title: 'Nineteen Eighty-Four',
      subjects: ['Dystopia', 'Politics'],
    ),
  };

  Future<void> _pretendNetwork() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final failure = failWith;
    if (failure != null) throw failure;
  }

  @override
  Future<CatalogueSearchResult> searchBooks({
    required String query,
    int page = 1,
  }) async {
    searchCalls++;
    await _pretendNetwork();

    final needle = query.trim().toLowerCase();
    final found = books.where((book) {
      final subjects = _details[book.workId]?.subjects ?? const <String>[];

      return book.title.toLowerCase().contains(needle) ||
          book.authorDisplay.toLowerCase().contains(needle) ||
          subjects.any((subject) => subject.toLowerCase() == needle);
    });

    return CatalogueSearchResult(
      books: List<CatalogueBookModel>.unmodifiable(found),
    );
  }

  @override
  Future<CatalogueBookDetailsModel> getBookDetails(String workId) async {
    await _pretendNetwork();

    final details = _details[workId.replaceFirst('/works/', '')];
    if (details == null) throw const NotFoundException();

    return details;
  }
}
