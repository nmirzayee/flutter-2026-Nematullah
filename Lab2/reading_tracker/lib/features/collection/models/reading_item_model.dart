import 'reading_status.dart';

/// One book on the user's shelf, stored on the MockAPI backend.
class ReadingItemModel {
  const ReadingItemModel({
    required this.id,
    required this.openLibraryId,
    required this.title,
    required this.author,
    required this.status,
    required this.pagesRead,
    required this.totalPages,
    required this.dateAdded,
    this.coverId,
    this.rating,
    this.review,
    this.createdAt,
  });

  /// Empty until the server has created the item.
  final String id;
  final String openLibraryId;
  final String title;
  final String author;
  final ReadingStatus status;
  final int pagesRead;
  final int totalPages;
  final DateTime dateAdded;
  final int? coverId;
  final int? rating;
  final String? review;
  final DateTime? createdAt;

  /// Derived values live in the model, never in build() (R16).
  double get progress {
    if (totalPages <= 0) return 0;

    return (pagesRead / totalPages).clamp(0.0, 1.0).toDouble();
  }

  int get progressPercent => (progress * 100).round();

  int get pagesLeft {
    final left = totalPages - pagesRead;

    return left < 0 ? 0 : left;
  }

  bool get isFinished => totalPages > 0 && pagesRead >= totalPages;

  String? get coverUrl {
    final cover = coverId;
    if (cover == null) return null;

    return 'https://covers.openlibrary.org/b/id/$cover-M.jpg';
  }

  factory ReadingItemModel.fromJson(Map<String, dynamic> json) {
    String requiredString(String field) {
      final value = json[field];

      if (value is! String) {
        throw FormatException('Invalid field: $field');
      }

      return value;
    }

    String? optionalString(String field) {
      final value = json[field];
      if (value == null) return null;

      if (value is! String) {
        throw FormatException('Invalid field: $field');
      }

      return value;
    }

    // Numbers are read as num and converted (R14).
    int requiredInt(String field) {
      final value = json[field];

      if (value is! num) {
        throw FormatException('Invalid field: $field');
      }

      return value.toInt();
    }

    int? optionalInt(String field) {
      final value = json[field];
      if (value == null) return null;

      if (value is! num) {
        throw FormatException('Invalid field: $field');
      }

      return value.toInt();
    }

    DateTime? optionalDate(String field) {
      final value = json[field];
      if (value == null) return null;

      // MockAPI's faker may send a unix timestamp in seconds.
      if (value is num) {
        return DateTime.fromMillisecondsSinceEpoch(
          (value * 1000).toInt(),
          isUtc: true,
        );
      }

      if (value is! String) {
        throw FormatException('Invalid field: $field');
      }

      // DateTime.parse throws FormatException for a bad date.
      return DateTime.parse(value);
    }

    final dateAdded = optionalDate('dateAdded');

    if (dateAdded == null) {
      throw const FormatException('Invalid field: dateAdded');
    }

    return ReadingItemModel(
      id: requiredString('id'),
      openLibraryId: requiredString('openLibraryId'),
      title: requiredString('title'),
      author: requiredString('author'),
      status: ReadingStatus.fromApi(requiredString('status')),
      pagesRead: requiredInt('pagesRead'),
      totalPages: requiredInt('totalPages'),
      dateAdded: dateAdded,
      coverId: optionalInt('coverId'),
      rating: optionalInt('rating'),
      review: optionalString('review'),
      createdAt: optionalDate('createdAt'),
    );
  }

  /// Full serialization; fromJson(toJson()) gives the same item back.
  Map<String, Object?> toJson() {
    return {
      'id': id,
      'openLibraryId': openLibraryId,
      'title': title,
      'author': author,
      'status': status.apiValue,
      'pagesRead': pagesRead,
      'totalPages': totalPages,
      'dateAdded': dateAdded.toUtc().toIso8601String(),
      'coverId': coverId,
      'rating': rating,
      'review': review,
      'createdAt': createdAt?.toUtc().toIso8601String(),
    };
  }

  /// The request body: the server owns id and createdAt.
  Map<String, Object?> toApiJson() {
    return toJson()
      ..remove('id')
      ..remove('createdAt');
  }

  ReadingItemModel copyWith({
    String? id,
    String? openLibraryId,
    String? title,
    String? author,
    ReadingStatus? status,
    int? pagesRead,
    int? totalPages,
    DateTime? dateAdded,
    int? coverId,
    int? rating,
    String? review,
    DateTime? createdAt,
  }) {
    return ReadingItemModel(
      id: id ?? this.id,
      openLibraryId: openLibraryId ?? this.openLibraryId,
      title: title ?? this.title,
      author: author ?? this.author,
      status: status ?? this.status,
      pagesRead: pagesRead ?? this.pagesRead,
      totalPages: totalPages ?? this.totalPages,
      dateAdded: dateAdded ?? this.dateAdded,
      coverId: coverId ?? this.coverId,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
