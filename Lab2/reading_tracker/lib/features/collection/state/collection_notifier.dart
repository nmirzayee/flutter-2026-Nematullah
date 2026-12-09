import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/collection_repository.dart';
import '../models/reading_item_model.dart';
import '../models/reading_status.dart';

/// State of the shelf (R17). Takes its repository through the constructor;
/// no BuildContext, mounted, SnackBar or Navigator here.
class CollectionNotifier extends ChangeNotifier {
  CollectionNotifier(this._repository, {ReadingStatus? initialFilter})
    : _statusFilter = initialFilter;

  final CollectionRepository _repository;

  List<ReadingItemModel> _items = const [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  ApiException? _error;

  /// A create / update / delete in flight. Kept apart from [isLoading] so the
  /// list does not turn into a spinner while one item is being saved.
  bool _isMutating = false;
  ApiException? _actionError;

  ReadingStatus? _statusFilter;

  /// Items exactly as the server returned them.
  List<ReadingItemModel> get items => _items;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  ApiException? get error => _error;
  bool get isMutating => _isMutating;
  ApiException? get actionError => _actionError;
  ReadingStatus? get statusFilter => _statusFilter;

  int get bookCount => _items.length;

  /// What the list shows: filtered by status and sorted by title. The
  /// server order in [items] is never sorted in place.
  List<ReadingItemModel> get visibleItems {
    final filter = _statusFilter;
    final visible = [
      for (final item in _items)
        if (filter == null || item.status == filter) item,
    ];

    visible.sort(
      (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    );

    return List<ReadingItemModel>.unmodifiable(visible);
  }

  /// Rule: a book cannot be on the shelf twice.
  bool containsBook(String openLibraryId) {
    return _items.any((item) => item.openLibraryId == openLibraryId);
  }

  void setStatusFilter(ReadingStatus? status) {
    if (_statusFilter == status) return;

    _statusFilter = status;
    notifyListeners();
  }

  Future<void> loadBooks() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _repository.getAll();
      _hasLoaded = true;
    } on ApiException catch (error) {
      _error = error;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Returns the item the server created, or null. A duplicate is refused
  /// without a request; a second tap while saving is ignored (R26).
  Future<ReadingItemModel?> addBook(ReadingItemModel item) async {
    if (_isMutating || containsBook(item.openLibraryId)) return null;

    return _mutate(() async {
      final created = await _repository.create(item);
      _items = [..._items, created];

      return created;
    });
  }

  Future<ReadingItemModel?> updateBook(ReadingItemModel item) async {
    if (_isMutating) return null;

    return _mutate(() async {
      final updated = await _repository.update(item);
      _items = [
        for (final existing in _items)
          existing.id == updated.id ? updated : existing,
      ];

      return updated;
    });
  }

  /// The item leaves the list only after the server confirmed it (R23).
  Future<bool> deleteBook(String id) async {
    if (_isMutating) return false;

    final deleted = await _mutate(() async {
      await _repository.delete(id);
      _items = [
        for (final item in _items)
          if (item.id != id) item,
      ];

      return true;
    });

    return deleted ?? false;
  }

  Future<T?> _mutate<T>(Future<T> Function() action) async {
    _isMutating = true;
    _actionError = null;
    notifyListeners();

    T? result;

    try {
      result = await action();
    } on ApiException catch (error) {
      _actionError = error;
    }

    _isMutating = false;
    notifyListeners();

    return result;
  }
}
