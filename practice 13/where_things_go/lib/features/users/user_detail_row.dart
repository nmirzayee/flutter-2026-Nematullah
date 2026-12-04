import 'package:flutter/material.dart';

class UserDetailRow extends StatelessWidget {
  const UserDetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        title: Text(label),
        subtitle: SelectableText(value),
      );
}
