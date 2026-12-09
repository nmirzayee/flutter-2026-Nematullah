import 'book_description_model.dart';

/// https://openlibrary.org/works/{id}.json - the nested `description`
/// object is parsed by BookDescriptionModel.fromJson (R13).
class CatalogueBookDetailsModel {
  const CatalogueBookDetailsModel({
    required this.title,
    this.description,
    this.subjects = const [],
  });

  final String title;
  final BookDescriptionModel? description;
  final List<String> subjects;

  factory CatalogueBookDetailsModel.fromJson(Map<String, dynamic> json) {
    final title = json['title'];

    if (title is! String) {
      throw const FormatException('Invalid field: title');
    }

    final rawDescription = json['description'];
    final rawSubjects = json['subjects'];

    if (rawSubjects != null && rawSubjects is! List) {
      throw const FormatException('Invalid field: subjects');
    }

    return CatalogueBookDetailsModel(
      title: title,
      description: rawDescription == null
          ? null
          : BookDescriptionModel.fromJson(rawDescription),
      subjects: rawSubjects is List
          ? List<String>.unmodifiable(rawSubjects.whereType<String>())
          : const [],
    );
  }

  Map<String, Object?> toJson() {
    return {
      'title': title,
      'description': description?.toJson(),
      'subjects': subjects,
    };
  }

  CatalogueBookDetailsModel copyWith({
    String? title,
    BookDescriptionModel? description,
    List<String>? subjects,
  }) {
    return CatalogueBookDetailsModel(
      title: title ?? this.title,
      description: description ?? this.description,
      subjects: subjects ?? this.subjects,
    );
  }
}
