import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required bool dark,
    required String? city,
    required String? avatarBase64,
  })  : _dark = dark,
        _city = city,
        _avatarBase64 = avatarBase64;

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _avatarBase64;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarBase64 => _avatarBase64;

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
}
