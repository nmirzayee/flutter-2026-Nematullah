import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/storage/settings_model.dart';
import 'camera_capture_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _busy = false;

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> _chooseGallery() async {
    setState(() => _busy = true);
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 70,
      );
      if (!mounted) return;
      if (picked == null) {
        _message(
          'No photo selected. Your current profile photo was not changed.',
        );
        return;
      }
      final bytes = await picked.readAsBytes();
      await _savePhoto(bytes);
    } on PlatformException catch (error) {
      _message('Could not select photo: ${error.message ?? 'device error'}');
    } catch (error) {
      _message('Could not save photo: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _takePhoto() async {
    // On Android/iOS, request the OS permission explicitly first.
    // On Chrome, camera permission is requested by the browser when the
    // CameraController initializes; permission_handler is not used for web.
    if (!kIsWeb) {
      final status = await Permission.camera.request();
      if (!mounted) return;
      if (status.isPermanentlyDenied) {
        await _showPermanentlyDeniedDialog();
        return;
      }
      if (!status.isGranted) {
        _message('Camera permission was not granted.');
        return;
      }
    }

    final bytes = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute<Uint8List>(builder: (_) => const CameraCaptureScreen()),
    );
    if (!mounted || bytes == null) return;
    await _savePhoto(bytes);
  }

  Future<void> _savePhoto(Uint8List bytes) async {
    final encoded = base64Encode(bytes);
    await context.read<SettingsModel>().setAvatarBase64(encoded);
    if (mounted) _message('Profile photo saved.');
  }

  Future<void> _showPermanentlyDeniedDialog() async {
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Camera permission is blocked'),
        content: const Text(
          'The operating system will not ask again. Open app settings and allow Camera permission.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (openSettings == true) await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final encoded = context.watch<SettingsModel>().avatarBase64;
    Uint8List? photoBytes;
    if (encoded != null && encoded.isNotEmpty) {
      try {
        photoBytes = base64Decode(encoded);
      } on FormatException {
        photoBytes = null;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: CircleAvatar(
            radius: 64,
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
            backgroundImage: photoBytes == null
                ? null
                : MemoryImage(photoBytes),
            child: photoBytes == null
                ? const Icon(Icons.person, size: 64)
                : null,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            'Your profile',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _busy ? null : _chooseGallery,
          icon: const Icon(Icons.photo_library),
          label: const Text('Choose photo'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _takePhoto,
          icon: const Icon(Icons.camera_alt),
          label: const Text('Take photo'),
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        const SizedBox(height: 12),
        const Text(
          'Choose photo opens the gallery. Take photo opens a live camera preview and captures a new image.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
