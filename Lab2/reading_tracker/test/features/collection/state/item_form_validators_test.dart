import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/collection/state/item_form_validators.dart';

void main() {
  test('total pages must be a positive whole number', () {
    expect(ItemFormValidators.totalPages(''), isNotNull);
    expect(ItemFormValidators.totalPages('0'), isNotNull);
    expect(ItemFormValidators.totalPages('abc'), isNotNull);
    expect(ItemFormValidators.totalPages('310'), isNull);
  });

  test('pages read cannot exceed the total (depends on another field)', () {
    expect(ItemFormValidators.pagesRead('311', '310'), isNotNull);
    expect(ItemFormValidators.pagesRead('-1', '310'), isNotNull);
    expect(ItemFormValidators.pagesRead('310', '310'), isNull);
  });

  test('rating is optional, but 1 to 5 when given', () {
    expect(ItemFormValidators.rating(''), isNull);
    expect(ItemFormValidators.rating('5'), isNull);
    expect(ItemFormValidators.rating('6'), isNotNull);
  });
}
