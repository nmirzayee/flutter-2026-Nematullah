import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/secure_store.dart';
import 'user.dart';
import 'user_detail_row.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _open(BuildContext context, Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No app can open this.')));
    }
  }

  @override
  Widget build(BuildContext context) => _detailScaffold(context);

  Widget _detailScaffold(BuildContext context) {
    final website = user.website?.trim();
    return Scaffold(
      appBar: AppBar(title: const Text('User details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 34,
              child: Text(
                user.name.isEmpty ? '?' : user.name[0],
                style: const TextStyle(fontSize: 26),
              ),
            ),
          ),
          const SizedBox(height: 16),
          UserDetailRow('ID', user.id.toString()),
          UserDetailRow('Name', user.name),
          UserDetailRow('Username', user.username),
          ListTile(
            leading: const Icon(Icons.email),
            title: Text(user.email),
            onTap: () =>
                _open(context, Uri(scheme: 'mailto', path: user.email)),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: Text(user.phone),
            onTap: user.phoneDigits.isEmpty
                ? null
                : () => _open(
                    context,
                    Uri(scheme: 'tel', path: user.phoneDigits),
                  ),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(website ?? 'Not provided'),
            onTap: website == null || website.isEmpty
                ? null
                : () {
                    final normalized = website.startsWith('http')
                        ? website
                        : 'https://$website';
                    _open(context, Uri.parse(normalized));
                  },
          ),
          const Divider(),
          const Text('Address', style: TextStyle(fontWeight: FontWeight.bold)),
          UserDetailRow('Street', user.address.street),
          UserDetailRow('Suite', user.address.suite),
          UserDetailRow('City', user.address.city),
          UserDetailRow('ZIP code', user.address.zipcode),
          UserDetailRow('Latitude', user.address.geo.lat.toString()),
          UserDetailRow('Longitude', user.address.geo.lng.toString()),
          const Divider(),
          const Text('Company', style: TextStyle(fontWeight: FontWeight.bold)),
          UserDetailRow('Name', user.company.name),
          UserDetailRow('Catch phrase', user.company.catchPhrase),
          if (kDebugMode)
            OutlinedButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copy token to clipboard (debug only)'),
              onPressed: () async {
                final token = await const SecureStore().readToken();
                if (!context.mounted || token == null) return;
                await Clipboard.setData(ClipboardData(text: token));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Debug token copied; it was not logged.'),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
