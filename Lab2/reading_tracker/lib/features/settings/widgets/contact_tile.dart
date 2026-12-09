import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// A mailto: or tel: link opened with launchUrl; the bool is checked (R27).
class ContactTile extends StatelessWidget {
  const ContactTile({
    super.key,
    required this.icon,
    required this.label,
    required this.uri,
  });

  final IconData icon;
  final String label;
  final Uri uri;

  Future<void> _open(BuildContext context) async {
    final opened = await launchUrl(uri);

    if (opened) return;
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('No app can open ${uri.scheme}: links.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(uri.path),
      onTap: () => _open(context),
    );
  }
}
