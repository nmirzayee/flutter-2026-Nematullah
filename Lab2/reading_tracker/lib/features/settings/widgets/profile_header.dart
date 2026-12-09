import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/settings_notifier.dart';
import 'profile_image.dart';

/// The avatar: the saved photo, or an icon.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.onChangePhoto});

  final VoidCallback onChangePhoto;

  @override
  Widget build(BuildContext context) {
    // select: rebuilds only when the photo path changes.
    final path = context.select<SettingsNotifier, String?>(
      (settings) => settings.profilePhotoPath,
    );

    return Column(
      children: [
        GestureDetector(
          onTap: onChangePhoto,
          child: CircleAvatar(
            radius: 44,
            foregroundImage: path == null ? null : profileImage(path),
            child: const Icon(Icons.person, size: 44),
          ),
        ),
        TextButton.icon(
          onPressed: onChangePhoto,
          icon: const Icon(Icons.photo_camera_outlined),
          label: const Text('Change photo'),
        ),
      ],
    );
  }
}
