import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

/// Tells you which build you are holding: version, build number, mode,
/// environment and API host.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, this.devHost});

  /// Debug-only runtime override from Settings, shown when set.
  final String? devHost;

  static String get buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          if (info == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(info.appName.isEmpty ? 'Users' : info.appName),
                subtitle: Text(
                  '${info.version} (${info.buildNumber}) · $buildMode · '
                  '${Env.name} · ${Env.host}',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.tag),
                title: const Text('Version'),
                subtitle: Text('${info.version} (${info.buildNumber})'),
              ),
              ListTile(
                leading: const Icon(Icons.build_outlined),
                title: const Text('Build mode'),
                subtitle: Text(buildMode),
              ),
              ListTile(
                leading: const Icon(Icons.layers_outlined),
                title: const Text('Environment'),
                subtitle: Text(Env.name),
              ),
              ListTile(
                leading: const Icon(Icons.dns_outlined),
                title: const Text('API host'),
                subtitle: Text(
                  Env.useFakes
                      ? '${Env.host} (USE_FAKES: network not used)'
                      : devHost == null
                      ? Env.host
                      : '$devHost (developer override of ${Env.host})',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.fingerprint),
                title: const Text('Application id'),
                subtitle: Text(info.packageName),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
                  applicationVersion: '${info.version} (${info.buildNumber})',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
