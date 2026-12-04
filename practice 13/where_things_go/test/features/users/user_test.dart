import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

const validUserJson = <String, dynamic>{
  'id': 1,
  'name': 'Leanne Graham',
  'username': 'Bret',
  'email': 'Sincere@april.biz',
  'phone': '1-770-736-8031 x56442',
  'website': 'hildegard.org',
  'address': {
    'street': 'Kulas Light',
    'suite': 'Apt. 556',
    'city': 'Gwenborough',
    'zipcode': '92998-3874',
    'geo': {'lat': '-37.3159', 'lng': '81.1496'},
  },
  'company': {
    'name': 'Romaguera-Crona',
    'catchPhrase': 'Multi-layered client-server neural-net',
  },
};

void main() {
  test('fromJson parses user 1 and nested address coordinates', () {
    final user = User.fromJson(validUserJson);

    expect(user.name, 'Leanne Graham');
    expect(user.address.city, 'Gwenborough');
    expect(user.address.geo.lat, -37.3159);
    expect(user.address.geo.lat, isA<double>());
  });

  test('fromJson rejects an id whose JSON type is String', () {
    final wrongTypeJson = <String, dynamic>{...validUserJson, 'id': '1'};

    expect(
      () => User.fromJson(wrongTypeJson),
      throwsA(isA<TypeError>()),
    );
  });
}
