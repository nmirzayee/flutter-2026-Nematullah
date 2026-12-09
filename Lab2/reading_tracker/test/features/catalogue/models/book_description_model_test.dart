import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/models/book_description_model.dart';

void main() {
  group('BookDescriptionModel.fromJson', () {
    test('accepts a plain string', () {
      expect(BookDescriptionModel.fromJson('Short.').value, 'Short.');
    });

    test('accepts the nested {type, value} object', () {
      final model = BookDescriptionModel.fromJson({
        'type': '/type/text',
        'value': 'Long.',
      });

      expect(model.value, 'Long.');
    });

    test('a wrong type throws FormatException', () {
      expect(
        () => BookDescriptionModel.fromJson({'value': 42}),
        throwsFormatException,
      );
      expect(() => BookDescriptionModel.fromJson(42), throwsFormatException);
    });

    test('round-trips', () {
      const model = BookDescriptionModel(value: 'Text');

      expect(BookDescriptionModel.fromJson(model.toJson()).value, 'Text');
    });
  });
}
