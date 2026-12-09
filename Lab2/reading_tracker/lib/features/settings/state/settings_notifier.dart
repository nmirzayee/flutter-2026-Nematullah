import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../collection/models/reading_status.dart';

/// Settings backed by shared_preferences (R20). The constructor reads them
/// synchronously, and main.dart builds it before runApp, so the first frame
/// already has the right theme - no flash.
///
/// Small, non-secret values only. The token is in secure storage; the photo
/// itself is a file in the documents directory, only its path is here.
class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._preferences)
    : _isDarkMode = _preferences.getBool(darkModeKey) ?? false,
      _defaultFilter = ReadingStatus.tryParse(
        _preferences.getString(defaultFilterKey),
      ),
      _profilePhotoPath = _preferences.getString(profilePhotoKey);

  static const String darkModeKey = 'is_dark_mode';
  static const String defaultFilterKey = 'default_filter';
  static const String profilePhotoKey = 'profile_photo_path';

  final SharedPreferences _preferences;

  bool _isDarkMode;
  ReadingStatus? _defaultFilter;
  String? _profilePhotoPath;

  bool get isDarkMode => _isDarkMode;

  /// null means "all books".
  ReadingStatus? get defaultFilter => _defaultFilter;

  String? get profilePhotoPath => _profilePhotoPath;

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;

    _isDarkMode = value;
    notifyListeners();
    await _preferences.setBool(darkModeKey, value);
  }

  Future<void> setDefaultFilter(ReadingStatus? value) async {
    if (_defaultFilter == value) return;

    _defaultFilter = value;
    notifyListeners();

    if (value == null) {
      await _preferences.remove(defaultFilterKey);
    } else {
      await _preferences.setString(defaultFilterKey, value.apiValue);
    }
  }

  Future<void> setProfilePhotoPath(String? path) async {
    _profilePhotoPath = path;
    notifyListeners();

    if (path == null) {
      await _preferences.remove(profilePhotoKey);
    } else {
      await _preferences.setString(profilePhotoKey, path);
    }
  }
}
