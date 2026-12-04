import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../../core/storage/settings_model.dart';
import '../about/about_screen.dart';
import '../auth/auth_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: const Text('Dark mode'),
          subtitle: const Text('Restored before the first frame after restart'),
          value: settings.dark,
          onChanged: (value) => settings.setDark(value),
        ),
        ListTile(
          title: const Text('Saved city filter'),
          subtitle: Text(settings.city ?? 'All cities'),
          leading: const Icon(Icons.location_city),
        ),
        // Gated: kDebugMode is a compile-time const, so this tile does not
        // exist in a release APK.
        if (kDebugMode)
          ListTile(
            leading: const Icon(Icons.developer_mode),
            title: const Text('Developer: API host'),
            subtitle: Text(
              settings.devHost == null
                  ? '${Env.host} (from build)'
                  : '${settings.devHost} (override · restart to apply)',
            ),
            onTap: () => _pickHost(context, settings),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About'),
          subtitle: const Text('Version, build mode, environment, host'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AboutScreen(devHost: settings.devHost),
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sign out'),
          subtitle: const Text('Deletes the secure authentication token'),
          onTap: () => context.read<AuthModel>().logout(),
        ),
      ],
    );
  }

  Future<void> _pickHost(BuildContext context, SettingsModel settings) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _HostDialog(initial: settings.devHost ?? Env.host),
    );
    if (result == null) return;
    await settings.setDevHost(result);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved. Hot restart to use the new host.'),
        ),
      );
    }
  }
}

/// Debug-only dialog; owns its controller so it is disposed with the route.
class _HostDialog extends StatefulWidget {
  const _HostDialog({required this.initial});

  final String initial;

  @override
  State<_HostDialog> createState() => _HostDialogState();
}

class _HostDialogState extends State<_HostDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Developer: API host'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'jsonplaceholder.typicode.com',
          helperText: 'Empty = use the build-time host',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(''),
          child: const Text('Reset'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
