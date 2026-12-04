import 'package:material_ui/material_ui.dart';

class UserDetailRow extends StatelessWidget {
  const UserDetailRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    title: Text(label),
    subtitle: SelectableText(value),
  );
}
