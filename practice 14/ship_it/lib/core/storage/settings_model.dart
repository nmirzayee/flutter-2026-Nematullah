import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required bool dark,
    required String? city,
    required String? avatarBase64,
    String? devHost,
  }) : _dark = dark,
       _city = city,
       _avatarBase64 = avatarBase64,
       _devHost = devHost;

  /// shared_preferences key for the debug-only API host override.
  static const devHostKey = 'devApiHost';

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _avatarBase64;
  String? _devHost;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarBase64 => _avatarBase64;

  /// Runtime API host chosen by a tester in a debug build; null = use Env.host.
  String? get devHost => _devHost;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _prefs.setBool('darkMode', value);
  }

  Future<void> setCity(String? value) async {
    _city = value;
    notifyListeners();
    if (value == null || value.isEmpty) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', value);
    }
  }

  /// Saves the selected profile image as Base64.
  /// This avoids relying on a native file path, which browsers do not expose.
  Future<void> setAvatarBase64(String? value) async {
    _avatarBase64 = value;
    notifyListeners();
    if (value == null || value.isEmpty) {
      await _prefs.remove('avatarImageBase64');
    } else {
      await _prefs.setString('avatarImageBase64', value);
    }
  }

  /// Debug builds only: stores a tester-chosen API host. Read once in
  /// main.dart, so it takes effect on the next (hot) restart.
  Future<void> setDevHost(String? value) async {
    _devHost = (value == null || value.trim().isEmpty) ? null : value.trim();
    notifyListeners();
    if (_devHost == null) {
      await _prefs.remove(devHostKey);
    } else {
      await _prefs.setString(devHostKey, _devHost!);
    }
  }
}
