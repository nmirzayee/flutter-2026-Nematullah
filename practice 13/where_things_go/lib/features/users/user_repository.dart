import 'user.dart';
import 'users_result.dart';

/// Contract consumed by UsersModel. Implementations may use HTTP or be fake.
abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
  Future<void> saveCurrentList(List<User> users);
  void close();
}

