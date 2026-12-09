import 'package:flutter_test/flutter_test.dart';
import 'package:warmup3_form/validators.dart';

void main() {
  group('validateEmail', () {
    test('empty and blank are rejected', () {
      expect(validateEmail(null), 'Enter your email');
      expect(validateEmail('   '), 'Enter your email');
    });
    test('malformed is rejected', () {
      expect(validateEmail('emily'), isNotNull);
      expect(validateEmail('emily@kbtu'), isNotNull);
    });
    test('valid passes, surrounding spaces ignored', () {
      expect(validateEmail(' emily@kbtu.kz '), isNull);
    });
  });

  group('validatePassword', () {
    test('too short', () => expect(validatePassword('a1'), 'At least 8 characters'));
    test('no digit', () => expect(validatePassword('abcdefgh'), 'Add at least one digit'));
    test('valid', () => expect(validatePassword('emilyspass1'), isNull));
  });
}
