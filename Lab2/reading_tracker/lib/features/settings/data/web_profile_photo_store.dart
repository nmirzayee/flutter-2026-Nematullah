import 'dart:convert';

import 'package:image_picker/image_picker.dart';

import 'profile_photo_store.dart';

/// The web has no documents directory, so the (already resized, ~50 KB)
/// photo is kept as a data: URL; settings put it in shared_preferences,
/// which on the web is the browser's localStorage and survives a reload.
class WebProfilePhotoStore implements ProfilePhotoStore {
  @override
  Future<String> save(XFile picked) async {
    final bytes = await picked.readAsBytes();
    final mimeType = picked.mimeType ?? 'image/jpeg';

    return 'data:$mimeType;base64,${base64Encode(bytes)}';
  }

  @override
  Future<void> delete(String reference) async {
    // Nothing to delete: the data lives only in the stored string.
  }
}
