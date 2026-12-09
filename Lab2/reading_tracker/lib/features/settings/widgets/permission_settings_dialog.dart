import 'package:material_ui/material_ui.dart';

/// Shown when the camera permission is permanently denied.
/// true = open the system settings.
class PermissionSettingsDialog extends StatelessWidget {
  const PermissionSettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Camera access is off'),
      content: const Text(
        'You turned off camera access for Reading Tracker. To take a profile '
        'photo, allow it in Settings > Apps > Reading Tracker > Permissions.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Not now'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Open settings'),
        ),
      ],
    );
  }
}
