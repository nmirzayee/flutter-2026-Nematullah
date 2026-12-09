import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/models/catalogue_book_model.dart';

void main() {
  final json = <String, dynamic>{
    'key': '/works/OL27482W',
    'title': 'The Hobbit',
    'author_name': ['J. R. R. Tolkien'],
    'cover_i': 6979861,
    'first_publish_year': 1937,
    'edition_count': 400,
    'description': {'type': '/type/text', 'value': 'There and back again.'},
  };

  group('CatalogueBookModel.fromJson', () {
    test('parses a valid object, including the nested description', () {
      final book = CatalogueBookModel.fromJson(json);

      expect(book.id, '/works/OL27482W');
      expect(book.workId, 'OL27482W');
      expect(book.authors, ['J. R. R. Tolkien']);
      expect(book.coverId, 6979861);
      expect(book.description?.value, 'There and back again.');
    });

    test('reads numbers as num: 1937.0 becomes 1937', () {
      final book = CatalogueBookModel.fromJson({
        ...json,
        'first_publish_year': 1937.0,
        'cover_i': 6979861.0,
      });

      expect(book.firstPublishYear, 1937);
      expect(book.coverId, 6979861);
    });

    test('missing optional fields become null or empty', () {
      final book = CatalogueBookModel.fromJson({'key': '/works/X', 'title': 'X'});

      expect(book.authors, isEmpty);
      expect(book.coverId, isNull);
      expect(book.coverUrl, isNull);
      expect(book.authorDisplay, 'Unknown author');
    });

    test('a wrong type throws FormatException naming the field', () {
      expect(
        () => CatalogueBookModel.fromJson({...json, 'cover_i': 'big'}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('cover_i'),
          ),
        ),
      );
    });

    test('toJson -> fromJson round-trips', () {
      final book = CatalogueBookModel.fromJson(json);
      final again = CatalogueBookModel.fromJson(book.toJson());

      expect(again.toJson(), book.toJson());
    });
  });
}
