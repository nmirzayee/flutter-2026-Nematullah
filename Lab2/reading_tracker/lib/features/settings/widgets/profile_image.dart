import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Turns a stored photo reference into an image: a data: URL (web) becomes
/// a MemoryImage, anything else is a file path (mobile / desktop).
ImageProvider profileImage(String reference) {
  if (reference.startsWith('data:')) {
    return MemoryImage(UriData.parse(reference).contentAsBytes());
  }

  return FileImage(File(reference));
}
