import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool isCreating = false;
  bool fromCache = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (exception) {
      error = exception;
      fromCache = false;
    } on FormatException catch (exception) {
      error = BadResponseException(exception.message);
      fromCache = false;
    } catch (exception) {
      // Surface unexpected plugin/storage errors instead of leaving a spinner.
      error = BadResponseException(exception.toString());
      fromCache = false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<User> createUser(User draft) async {
    if (isCreating) {
      throw const BadResponseException('A save request is already running');
    }
    isCreating = true;
    notifyListeners();
    try {
      final created = await _repo.create(draft);
      items = [created, ...items];
      await _repo.saveCurrentList(items);
      fromCache = false;
      return created;
    } finally {
      isCreating = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _repo.close();
    super.dispose();
  }
}
