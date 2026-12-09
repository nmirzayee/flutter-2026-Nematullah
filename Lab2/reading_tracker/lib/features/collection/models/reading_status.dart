/// The shelf status of a book. The wire value is a string; in Dart it is an
/// enum, so every switch on it is exhaustive.
enum ReadingStatus {
  wantToRead('want_to_read', 'Want to read'),
  reading('reading', 'Currently reading'),
  completed('completed', 'Completed');

  const ReadingStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  /// Throws FormatException for an unknown value, so the repository turns it
  /// into BadResponseException (R15).
  static ReadingStatus fromApi(String value) {
    for (final status in values) {
      if (status.apiValue == value) return status;
    }

    throw FormatException('Invalid field: status ("$value")');
  }

  /// Like [fromApi] but returns null for anything unknown (settings).
  static ReadingStatus? tryParse(String? value) {
    for (final status in values) {
      if (status.apiValue == value) return status;
    }

    return null;
  }
}
