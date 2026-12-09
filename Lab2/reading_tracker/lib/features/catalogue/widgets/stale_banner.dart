import 'package:material_ui/material_ui.dart';

/// "Saved 2 h ago" - how old the cached copy is.
String describeAge(Duration age) {
  if (age.inMinutes < 1) return 'just now';
  if (age.inHours < 1) return '${age.inMinutes} min ago';
  if (age.inDays < 1) return '${age.inHours} h ago';
  return '${age.inDays} d ago';
}

/// Shown only when the list came from the offline cache (R30).
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.savedAt, required this.onRetry});

  final DateTime savedAt;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final age = describeAge(DateTime.now().difference(savedAt));

    return MaterialBanner(
      leading: const Icon(Icons.cloud_off_outlined),
      content: Text('Offline - showing results saved $age.'),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
