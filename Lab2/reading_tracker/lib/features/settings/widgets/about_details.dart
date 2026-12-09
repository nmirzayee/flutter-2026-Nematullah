import 'package:material_ui/material_ui.dart';

import '../../../core/env.dart';
import 'contact_tile.dart';

/// The rows of the About screen.
class AboutDetails extends StatelessWidget {
  const AboutDetails({super.key, required this.version});

  /// "1.0.1 (2)" - versionName (versionCode).
  final String version;

  @override
  Widget build(BuildContext context) {
    final environment = Env.useFakes ? '${Env.name} (fakes)' : Env.name;
    final collectionHost = Env.useFakes ? 'none - fake data' : Env.host;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Icon(Icons.menu_book_rounded, size: 64),
        const SizedBox(height: 8),
        Text(
          'Reading Tracker',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        ListTile(title: const Text('Version'), subtitle: Text(version)),
        ListTile(title: const Text('Build mode'), subtitle: Text(Env.buildMode)),
        ListTile(title: const Text('Environment'), subtitle: Text(environment)),
        ListTile(title: const Text('Host'), subtitle: Text(collectionHost)),
        const Divider(),
        ContactTile(
          icon: Icons.email_outlined,
          label: 'Write to us',
          uri: Uri(
            scheme: 'mailto',
            path: 'readingtracker@example.com',
            query: 'subject=Reading%20Tracker',
          ),
        ),
        ContactTile(
          icon: Icons.phone_outlined,
          label: 'Call us',
          uri: Uri(scheme: 'tel', path: '+77000000000'),
        ),
        ListTile(
          leading: const Icon(Icons.description_outlined),
          title: const Text('Licences'),
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'Reading Tracker',
            applicationVersion: version,
          ),
        ),
      ],
    );
  }
}
