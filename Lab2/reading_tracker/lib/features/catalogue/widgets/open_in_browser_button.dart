import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens https://openlibrary.org/works/{id} and checks the bool (R27).
class OpenInBrowserButton extends StatelessWidget {
  const OpenInBrowserButton({super.key, required this.workId});

  final String workId;

  Future<void> _open(BuildContext context) async {
    final uri = Uri(
      scheme: 'https',
      host: 'openlibrary.org',
      path: '/works/$workId',
    );
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (opened) return;
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No app could open the link.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _open(context),
      icon: const Icon(Icons.open_in_browser),
      label: const Text('Open in Open Library'),
    );
  }
}
