import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/storage/settings_model.dart';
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
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sign out'),
          subtitle: const Text('Deletes the secure authentication token'),
          onTap: () => context.read<AuthModel>().logout(),
        ),
      ],
    );
  }
}
