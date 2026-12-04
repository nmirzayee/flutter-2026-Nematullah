import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/env.dart';

void main() {
  test('defaults without --dart-define are the local public host', () {
    // `flutter test` passes no defines, so these are the declared defaults.
    expect(Env.name, 'local');
    expect(Env.host, 'jsonplaceholder.typicode.com');
    expect(Env.useFakes, isFalse);
  });
}
