import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/book_cover.dart';
import '../models/reading_item_model.dart';
import 'item_actions_menu.dart';

class CollectionBookCard extends StatelessWidget {
  const CollectionBookCard({
    super.key,
    required this.item,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  final ReadingItemModel item;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookCover(url: item.coverUrl, width: 60, height: 88),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: textTheme.titleMedium),
                  Text(item.author, style: textTheme.bodySmall),
                  const SizedBox(height: 6),
                  Text(item.status.label, style: textTheme.labelMedium),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: item.progress, minHeight: 6),
                  const SizedBox(height: 4),
                  Text(
                    '${item.pagesRead} / ${item.totalPages} pages '
                    '(${item.progressPercent}%)',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            ItemActionsMenu(
              enabled: !isBusy,
              onEdit: onEdit,
              onDelete: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
