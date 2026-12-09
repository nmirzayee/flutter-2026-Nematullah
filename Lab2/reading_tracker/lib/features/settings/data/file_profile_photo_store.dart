import 'dart:io';

import 'package:image_picker/image_picker.dart';

import 'profile_photo_store.dart';

/// image_picker hands back a file in the cache / temporary directory, which
/// the OS may delete. The photo is copied into the application documents
/// directory (given by main.dart) and only that path is stored (R32).
class FileProfilePhotoStore implements ProfilePhotoStore {
  FileProfilePhotoStore(this._documentsDirectory);

  final Directory _documentsDirectory;

  @override
  Future<String> save(XFile picked) async {
    final folder = Directory('${_documentsDirectory.path}/profile');
    await folder.create(recursive: true);

    final name = picked.name;
    final extension = name.contains('.')
        ? name.substring(name.lastIndexOf('.'))
        : '.jpg';
    // A new name each time, so Image.file does not show the cached old photo.
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final path = '${folder.path}/photo_$stamp$extension';

    await picked.saveTo(path);

    return path;
  }

  @override
  Future<void> delete(String reference) async {
    final file = File(reference);

    if (await file.exists()) {
      await file.delete();
    }
  }
}
