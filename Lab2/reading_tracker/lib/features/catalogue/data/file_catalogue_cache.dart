import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import '../models/catalogue_book_model.dart';
import '../models/catalogue_search_result.dart';
import 'catalogue_cache.dart';

/// Writes the last good list into getApplicationDocumentsDirectory()
/// (passed in by main.dart), never into the temporary directory (R30, R32).
/// The timestamp is written with the file and parsed back.
class FileCatalogueCache implements CatalogueCache {
  FileCatalogueCache(this._directory);

  final Directory _directory;

  File _fileFor(String query) {
    final key = query.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      '_',
    );
    final safeKey = key.length > 60 ? key.substring(0, 60) : key;

    return File('${_directory.path}/catalogue_cache/$safeKey.json');
  }

  @override
  Future<void> save(
    String query,
    List<CatalogueBookModel> books,
    DateTime savedAt,
  ) async {
    final file = _fileFor(query);
    final content = jsonEncode({
      'query': query,
      'savedAt': savedAt.toUtc().toIso8601String(),
      'books': books.map((book) => book.toJson()).toList(),
    });

    try {
      await file.parent.create(recursive: true);
      await file.writeAsString(content, flush: true);
    } on FileSystemException catch (error) {
      // A full disk must not hide fresh results from the user.
      log('cache write failed: ${error.message}', name: 'cache');
    }
  }

  @override
  Future<CatalogueSearchResult?> load(String query) async {
    final file = _fileFor(query);

    try {
      if (!await file.exists()) return null;

      final decoded = jsonDecode(await file.readAsString());

      if (decoded is! Map) return null;

      final rawBooks = decoded['books'];
      final rawSavedAt = decoded['savedAt'];

      if (rawBooks is! List || rawSavedAt is! String) return null;

      final books = <CatalogueBookModel>[];

      for (final item in rawBooks) {
        if (item is! Map) return null;

        books.add(CatalogueBookModel.fromJson(Map<String, dynamic>.from(item)));
      }

      return CatalogueSearchResult(
        books: List<CatalogueBookModel>.unmodifiable(books),
        isStale: true,
        savedAt: DateTime.parse(rawSavedAt).toLocal(),
      );
    } on FormatException catch (error) {
      log('cache is corrupt: ${error.message}', name: 'cache');
      return null;
    } on FileSystemException catch (error) {
      log('cache read failed: ${error.message}', name: 'cache');
      return null;
    }
  }
}
