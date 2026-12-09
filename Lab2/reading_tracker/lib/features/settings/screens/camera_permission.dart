import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../widgets/permission_settings_dialog.dart';

/// The camera permission flow, run at the tap (R31). Every status is handled:
/// granted / limited -> go on; denied -> ask; permanently denied -> our
/// dialog -> openAppSettings(); restricted -> explain.
Future<bool> ensureCameraPermission(BuildContext context) async {
  var status = await Permission.camera.status;

  if (status.isDenied) {
    status = await Permission.camera.request();
  }

  if (status.isGranted || status.isLimited) return true;

  if (!context.mounted) return false;

  if (status.isPermanentlyDenied) {
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (_) => const PermissionSettingsDialog(),
    );

    if (openSettings == true) {
      final opened = await openAppSettings();

      if (!opened && context.mounted) {
        _tell(context, 'Could not open the system settings.');
      }
    }

    return false;
  }

  if (status.isRestricted) {
    _tell(context, 'The camera is restricted on this device.');
    return false;
  }

  _tell(context, 'Without the camera you can still pick from the gallery.');
  return false;
}

void _tell(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
