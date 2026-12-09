import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/open_library_repository.dart';
import '../models/catalogue_book_model.dart';

/// State of the catalogue list (R17): loading / error / items / stale flag.
class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repository);

  final OpenLibraryRepository _repository;

  /// The first search the list runs, so the screen is never blank.
  static const String defaultQuery = 'harry';

  List<CatalogueBookModel> _books = const [];
  bool _isLoading = false;
  bool _hasSearched = false;
  bool _isStale = false;
  DateTime? _savedAt;
  ApiException? _error;
  String _query = '';

  /// Each search gets a number; an answer to an older search is ignored, so
  /// typing fast never shows the results of a previous query (R12).
  int _requestId = 0;
  bool _disposed = false;

  List<CatalogueBookModel> get books => _books;
  bool get isLoading => _isLoading;
  bool get hasSearched => _hasSearched;
  bool get isStale => _isStale;
  DateTime? get savedAt => _savedAt;
  ApiException? get error => _error;
  String get query => _query;

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final requestId = ++_requestId;
    _query = trimmed;
    _isLoading = true;
    _hasSearched = true;
    _error = null;
    _notify();

    try {
      final result = await _repository.searchBooks(query: trimmed);
      if (requestId != _requestId) return;

      _books = result.books;
      _isStale = result.isStale;
      _savedAt = result.savedAt;
    } on ApiException catch (error) {
      if (requestId != _requestId) return;

      _books = const [];
      _isStale = false;
      _savedAt = null;
      _error = error;
    }

    _isLoading = false;
    _notify();
  }

  /// Pull to refresh and Retry both run the current query again.
  Future<void> refresh() {
    return search(_query.isEmpty ? defaultQuery : _query);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
