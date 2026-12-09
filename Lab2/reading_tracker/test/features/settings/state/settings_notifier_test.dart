import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/collection/models/reading_status.dart';
import 'package:reading_tracker/features/settings/state/settings_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('defaults: light theme, all books, no photo', () async {
    final settings = SettingsNotifier(await SharedPreferences.getInstance());

    expect(settings.isDarkMode, isFalse);
    expect(settings.defaultFilter, isNull);
    expect(settings.profilePhotoPath, isNull);
  });

  test('settings survive a restart (a new notifier reads them)', () async {
    final first = SettingsNotifier(await SharedPreferences.getInstance());
    await first.setDarkMode(true);
    await first.setDefaultFilter(ReadingStatus.reading);
    await first.setProfilePhotoPath('/docs/profile/photo_1.jpg');

    final restarted = SettingsNotifier(await SharedPreferences.getInstance());

    expect(restarted.isDarkMode, isTrue);
    expect(restarted.defaultFilter, ReadingStatus.reading);
    expect(restarted.profilePhotoPath, '/docs/profile/photo_1.jpg');
  });
}
