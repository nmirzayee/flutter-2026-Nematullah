import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/collection/models/reading_item_model.dart';
import 'package:reading_tracker/features/collection/models/reading_status.dart';

void main() {
  final json = <String, dynamic>{
    'id': '1',
    'openLibraryId': '/works/OL27482W',
    'title': 'The Hobbit',
    'author': 'J. R. R. Tolkien',
    'status': 'reading',
    'pagesRead': 120,
    'totalPages': 300,
    'dateAdded': '2026-11-20T00:00:00.000Z',
    'coverId': 6979861,
    'rating': 5,
    'review': 'Great',
    'createdAt': '2026-11-20T10:00:00.000Z',
  };

  group('ReadingItemModel.fromJson', () {
    test('parses a valid object', () {
      final item = ReadingItemModel.fromJson(json);

      expect(item.status, ReadingStatus.reading);
      expect(item.pagesRead, 120);
      expect(item.dateAdded, DateTime.utc(2026, 11, 20));
      expect(item.review, 'Great');
    });

    test('reads numbers as num: 120.0 becomes 120', () {
      final item = ReadingItemModel.fromJson({...json, 'pagesRead': 120.0});

      expect(item.pagesRead, 120);
    });

    test('nullable fields may be null', () {
      final item = ReadingItemModel.fromJson({
        ...json,
        'rating': null,
        'review': null,
        'coverId': null,
        'createdAt': null,
      });

      expect(item.rating, isNull);
      expect(item.review, isNull);
      expect(item.coverUrl, isNull);
    });

    test('a wrong type throws FormatException naming the field', () {
      expect(
        () => ReadingItemModel.fromJson({...json, 'pagesRead': 'many'}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('pagesRead'),
          ),
        ),
      );
    });

    test('an unknown status throws FormatException', () {
      expect(
        () => ReadingItemModel.fromJson({...json, 'status': 'lost'}),
        throwsFormatException,
      );
    });

    test('a bad date throws FormatException', () {
      expect(
        () => ReadingItemModel.fromJson({...json, 'dateAdded': 'yesterday'}),
        throwsFormatException,
      );
    });

    test('toJson -> fromJson round-trips', () {
      final item = ReadingItemModel.fromJson(json);

      expect(ReadingItemModel.fromJson(item.toJson()).toJson(), item.toJson());
    });

    test('toApiJson leaves out the server fields id and createdAt', () {
      final body = ReadingItemModel.fromJson(json).toApiJson();

      expect(body.containsKey('id'), isFalse);
      expect(body.containsKey('createdAt'), isFalse);
      expect(body['status'], 'reading');
    });
  });

  group('ReadingItemModel derived values', () {
    test('progress is pagesRead / totalPages', () {
      final item = ReadingItemModel.fromJson(json);

      expect(item.progress, closeTo(0.4, 0.0001));
      expect(item.progressPercent, 40);
      expect(item.pagesLeft, 180);
    });

    test('progress never goes above 100 % or below 0', () {
      final over = ReadingItemModel.fromJson({...json, 'pagesRead': 999});
      final empty = ReadingItemModel.fromJson({...json, 'totalPages': 0});

      expect(over.progress, 1.0);
      expect(over.pagesLeft, 0);
      expect(over.isFinished, isTrue);
      expect(empty.progress, 0);
    });
  });
}
