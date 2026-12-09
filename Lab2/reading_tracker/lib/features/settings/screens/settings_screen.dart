import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_routes.dart';
import '../../auth/state/auth_notifier.dart';
import '../../collection/models/reading_status.dart';
import '../../collection/state/collection_notifier.dart';
import '../data/profile_photo_store.dart';
import '../state/settings_notifier.dart';
import '../widgets/filter_choice_dialog.dart';
import '../widgets/photo_source_sheet.dart';
import '../widgets/profile_header.dart';
import '../widgets/sign_out_dialog.dart';
import 'camera_permission.dart';

/// Dark mode, the default shelf filter, the profile photo and sign out.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _tell(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _changePhoto(BuildContext context) async {
    final store = context.read<ProfilePhotoStore>();

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => const PhotoSourceSheet(),
    );

    if (source == null || !context.mounted) return;

    // On the web the browser asks for the camera itself; permission_handler
    // is only for the Android / iOS runtime permission.
    if (source == ImageSource.camera && !kIsWeb) {
      final allowed = await ensureCameraPermission(context);
      if (!allowed || !context.mounted) return;
    }

    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      // Cancel returns null: nothing changes.
      if (picked == null || !context.mounted) return;

      final settings = context.read<SettingsNotifier>();
      final oldPath = settings.profilePhotoPath;
      final newPath = await store.save(picked);
      await settings.setProfilePhotoPath(newPath);

      if (oldPath != null) await store.delete(oldPath);
    } on PlatformException catch (error) {
      if (context.mounted) _tell(context, 'No photo: ${error.message}');
    } on FileSystemException catch (error) {
      if (context.mounted) _tell(context, 'Could not save: ${error.message}');
    }
  }

  Future<void> _chooseFilter(BuildContext context) async {
    final settings = context.read<SettingsNotifier>();
    final choice = await showDialog<String>(
      context: context,
      builder: (_) => FilterChoiceDialog(current: settings.defaultFilter),
    );

    if (choice == null || !context.mounted) return;

    final status = ReadingStatus.tryParse(choice);
    context.read<CollectionNotifier>().setStatusFilter(status);
    await settings.setDefaultFilter(status);
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const SignOutDialog(),
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<AuthNotifier>().signOut();

    if (!context.mounted) return;

    unawaited(
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProfileHeader(onChangePhoto: () => _changePhoto(context)),
          const SizedBox(height: 16),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: settings.isDarkMode,
            onChanged: (value) {
              unawaited(context.read<SettingsNotifier>().setDarkMode(value));
            },
          ),
          ListTile(
            leading: const Icon(Icons.filter_list),
            title: const Text('Default shelf filter'),
            subtitle: Text(settings.defaultFilter?.label ?? 'All books'),
            onTap: () => _chooseFilter(context),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            subtitle: const Text('Version, build mode, environment'),
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
