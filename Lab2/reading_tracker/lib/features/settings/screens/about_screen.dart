import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../widgets/about_details.dart';

/// Version (1.0.x (N)), build mode, environment and host - from
/// package_info_plus and Env (R41).
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // Created once per State (late final), so build() never starts a new Future.
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _packageInfo,
        builder: (context, snapshot) {
          final info = snapshot.data;

          return AboutDetails(
            version: info == null
                ? '...'
                : '${info.version} (${info.buildNumber})',
          );
        },
      ),
    );
  }
}
