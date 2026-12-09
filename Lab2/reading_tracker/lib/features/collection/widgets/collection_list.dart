import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_view.dart';
import '../models/reading_item_model.dart';
import 'collection_book_card.dart';

/// The data state of the shelf.
class CollectionList extends StatelessWidget {
  const CollectionList({
    super.key,
    required this.items,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
    required this.onClearFilter,
  });

  final List<ReadingItemModel> items;
  final bool isBusy;
  final ValueChanged<ReadingItemModel> onEdit;
  final ValueChanged<ReadingItemModel> onDelete;
  final VoidCallback onClearFilter;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyView(
        icon: Icons.filter_list_off,
        title: 'No books with this status',
        message: 'Your shelf has books, just not with this status.',
        actionLabel: 'Show all',
        onAction: onClearFilter,
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];

        return CollectionBookCard(
          item: item,
          isBusy: isBusy,
          onEdit: () => onEdit(item),
          onDelete: () => onDelete(item),
        );
      },
    );
  }
}
