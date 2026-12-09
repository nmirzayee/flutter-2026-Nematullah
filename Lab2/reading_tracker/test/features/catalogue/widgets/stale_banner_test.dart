import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/widgets/stale_banner.dart';

void main() {
  test('describeAge says how old the cache is', () {
    expect(describeAge(const Duration(seconds: 20)), 'just now');
    expect(describeAge(const Duration(minutes: 5)), '5 min ago');
    expect(describeAge(const Duration(hours: 2, minutes: 10)), '2 h ago');
    expect(describeAge(const Duration(days: 3)), '3 d ago');
  });
}
