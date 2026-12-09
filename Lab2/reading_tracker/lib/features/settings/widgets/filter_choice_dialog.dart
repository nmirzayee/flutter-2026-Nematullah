import 'package:material_ui/material_ui.dart';

import '../../collection/models/reading_status.dart';

/// Picks the default shelf filter. Returns the status' apiValue, or [all];
/// null means the dialog was dismissed.
class FilterChoiceDialog extends StatelessWidget {
  const FilterChoiceDialog({super.key, required this.current});

  final ReadingStatus? current;

  static const String all = 'all';

  @override
  Widget build(BuildContext context) {
    Widget option(String value, String label, bool selected) {
      return SimpleDialogOption(
        onPressed: () => Navigator.of(context).pop(value),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            if (selected) const Icon(Icons.check),
          ],
        ),
      );
    }

    return SimpleDialog(
      title: const Text('Default shelf filter'),
      children: [
        option(all, 'All books', current == null),
        for (final status in ReadingStatus.values)
          option(status.apiValue, status.label, current == status),
      ],
    );
  }
}
