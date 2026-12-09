/// Open Library sends `description` either as a plain string or as a nested
/// object {"type": "/type/text", "value": "..."}. This nested object has its
/// own fromJson (R13).
class BookDescriptionModel {
  const BookDescriptionModel({required this.value});

  final String value;

  factory BookDescriptionModel.fromJson(Object? json) {
    if (json is String) {
      return BookDescriptionModel(value: json);
    }

    if (json is Map) {
      final value = json['value'];

      if (value is String) {
        return BookDescriptionModel(value: value);
      }

      throw const FormatException('Invalid field: description.value');
    }

    throw const FormatException('Invalid field: description');
  }

  Map<String, Object?> toJson() {
    return {'type': '/type/text', 'value': value};
  }

  BookDescriptionModel copyWith({String? value}) {
    return BookDescriptionModel(value: value ?? this.value);
  }
}
