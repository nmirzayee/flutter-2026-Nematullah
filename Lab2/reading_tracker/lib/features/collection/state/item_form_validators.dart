/// Validators of the item form. Pure functions, so each rule has a test.
class ItemFormValidators {
  ItemFormValidators._();

  static String? notEmpty(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required.';
    return null;
  }

  static String? totalPages(String? value) {
    final pages = int.tryParse(value?.trim() ?? '');

    if (pages == null) return 'Enter a whole number.';
    if (pages <= 0) return 'Must be more than 0.';
    if (pages > 20000) return 'That is a very long book.';
    return null;
  }

  /// Depends on another field: pages read cannot exceed the total.
  static String? pagesRead(String? value, String totalPagesText) {
    final pagesRead = int.tryParse(value?.trim() ?? '');
    final total = int.tryParse(totalPagesText.trim());

    if (pagesRead == null) return 'Enter a whole number.';
    if (pagesRead < 0) return 'Cannot be negative.';
    if (total != null && pagesRead > total) return 'More than the total.';
    return null;
  }

  static String? rating(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;

    final rating = int.tryParse(text);
    if (rating == null || rating < 1 || rating > 5) return 'From 1 to 5.';
    return null;
  }
}
