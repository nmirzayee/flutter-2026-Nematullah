import 'book_description_model.dart';

/// One document of https://openlibrary.org/search.json.
class CatalogueBookModel {
  const CatalogueBookModel({
    required this.id,
    required this.title,
    required this.authors,
    this.coverId,
    this.firstPublishYear,
    this.editionCount,
    this.description,
  });

  /// The work key, e.g. "/works/OL82563W".
  final String id;
  final String title;
  final List<String> authors;
  final int? coverId;
  final int? firstPublishYear;
  final int? editionCount;
  final BookDescriptionModel? description;

  /// "OL82563W" - used in /works/{workId}.json and in the browser link.
  String get workId => id.replaceFirst('/works/', '');

  String get authorDisplay {
    return authors.isEmpty ? 'Unknown author' : authors.join(', ');
  }

  String? get coverUrl {
    final cover = coverId;
    if (cover == null) return null;

    return 'https://covers.openlibrary.org/b/id/$cover-M.jpg';
  }

  factory CatalogueBookModel.fromJson(Map<String, dynamic> json) {
    final id = json['key'];
    final title = json['title'];

    if (id is! String) {
      throw const FormatException('Invalid field: key');
    }

    if (title is! String) {
      throw const FormatException('Invalid field: title');
    }

    final rawDescription = json['description'];

    return CatalogueBookModel(
      id: id,
      title: title,
      authors: _stringList(json['author_name'], 'author_name'),
      coverId: _optionalInt(json['cover_i'], 'cover_i'),
      firstPublishYear: _optionalInt(
        json['first_publish_year'],
        'first_publish_year',
      ),
      editionCount: _optionalInt(json['edition_count'], 'edition_count'),
      description: rawDescription == null
          ? null
          : BookDescriptionModel.fromJson(rawDescription),
    );
  }

  static List<String> _stringList(Object? value, String field) {
    if (value == null) return const [];

    if (value is! List) {
      throw FormatException('Invalid field: $field');
    }

    final result = <String>[];

    for (final item in value) {
      if (item is! String) {
        throw FormatException('Invalid field: $field');
      }

      result.add(item);
    }

    return List<String>.unmodifiable(result);
  }

  /// JSON numbers are read as num and converted (R14).
  static int? _optionalInt(Object? value, String field) {
    if (value == null) return null;

    if (value is! num) {
      throw FormatException('Invalid field: $field');
    }

    return value.toInt();
  }

  Map<String, Object?> toJson() {
    return {
      'key': id,
      'title': title,
      'author_name': authors,
      'cover_i': coverId,
      'first_publish_year': firstPublishYear,
      'edition_count': editionCount,
      'description': description?.toJson(),
    };
  }

  CatalogueBookModel copyWith({
    String? id,
    String? title,
    List<String>? authors,
    int? coverId,
    int? firstPublishYear,
    int? editionCount,
    BookDescriptionModel? description,
  }) {
    return CatalogueBookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      authors: authors ?? this.authors,
      coverId: coverId ?? this.coverId,
      firstPublishYear: firstPublishYear ?? this.firstPublishYear,
      editionCount: editionCount ?? this.editionCount,
      description: description ?? this.description,
    );
  }
}
