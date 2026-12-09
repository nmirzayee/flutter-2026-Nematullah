import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/models/catalogue_book_details_model.dart';

void main() {
  group('CatalogueBookDetailsModel.fromJson', () {
    test('parses title, nested description and subjects', () {
      final details = CatalogueBookDetailsModel.fromJson({
        'title': 'The Hobbit',
        'description': {'type': '/type/text', 'value': 'A dragon.'},
        'subjects': ['Fantasy', 'Dragons'],
      });

      expect(details.title, 'The Hobbit');
      expect(details.description?.value, 'A dragon.');
      expect(details.subjects, ['Fantasy', 'Dragons']);
    });

    test('a missing description is null, not an error', () {
      final details = CatalogueBookDetailsModel.fromJson({'title': 'X'});

      expect(details.description, isNull);
      expect(details.subjects, isEmpty);
    });

    test('a wrong type throws FormatException', () {
      expect(
        () => CatalogueBookDetailsModel.fromJson({'title': 7}),
        throwsFormatException,
      );
      expect(
        () => CatalogueBookDetailsModel.fromJson({
          'title': 'X',
          'subjects': 'Fantasy',
        }),
        throwsFormatException,
      );
    });

    test('round-trips', () {
      final details = CatalogueBookDetailsModel.fromJson({
        'title': 'X',
        'description': 'Plain',
        'subjects': ['A'],
      });
      final again = CatalogueBookDetailsModel.fromJson(details.toJson());

      expect(again.toJson(), details.toJson());
    });
  });
}
