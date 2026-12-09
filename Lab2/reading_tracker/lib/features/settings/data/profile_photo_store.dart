import 'package:image_picker/image_picker.dart';

/// Keeps a picked photo somewhere that survives a restart (R32) and returns
/// a reference to it: a file path on mobile/desktop, a data: URL on the web.
/// Only that reference is stored in shared_preferences.
abstract interface class ProfilePhotoStore {
  Future<String> save(XFile picked);

  Future<void> delete(String reference);
}
