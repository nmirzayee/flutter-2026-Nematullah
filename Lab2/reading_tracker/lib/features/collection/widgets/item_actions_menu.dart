import 'package:material_ui/material_ui.dart';

/// Edit / Delete menu of a shelf item; disabled while a request is in flight.
class ItemActionsMenu extends StatelessWidget {
  const ItemActionsMenu({
    super.key,
    required this.enabled,
    required this.onEdit,
    required this.onDelete,
  });

  final bool enabled;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static const String _edit = 'edit';
  static const String _delete = 'delete';

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      enabled: enabled,
      tooltip: 'Book actions',
      onSelected: (action) {
        if (action == _edit) onEdit();
        if (action == _delete) onDelete();
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: _edit,
          child: ListTile(
            leading: Icon(Icons.edit_outlined),
            title: Text('Edit'),
          ),
        ),
        PopupMenuItem(
          value: _delete,
          child: ListTile(
            leading: Icon(Icons.delete_outline),
            title: Text('Delete'),
          ),
        ),
      ],
    );
  }
}
