import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/open_library_repository.dart';
import '../models/catalogue_book_details_model.dart';

/// State of one detail screen. It is created by that screen's route and
/// disposed when the route is popped; an answer that arrives after that is
/// ignored, so popping during a load leaves the console clean (R12).
class BookDetailsNotifier extends ChangeNotifier {
  BookDetailsNotifier(this._repository, this.workId);

  final OpenLibraryRepository _repository;
  final String workId;

  CatalogueBookDetailsModel? _details;
  bool _isLoading = false;
  ApiException? _error;
  bool _disposed = false;

  CatalogueBookDetailsModel? get details => _details;
  bool get isLoading => _isLoading;
  ApiException? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    _notify();

    try {
      final details = await _repository.getBookDetails(workId);
      if (_disposed) return;

      _details = details;
    } on ApiException catch (error) {
      if (_disposed) return;

      _error = error;
    }

    _isLoading = false;
    _notify();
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
