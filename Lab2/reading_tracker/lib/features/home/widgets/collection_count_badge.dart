import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../collection/state/collection_notifier.dart';

/// The number of books on the shelf, on the navigation destination.
class CollectionCountBadge extends StatelessWidget {
  const CollectionCountBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // select, not watch: this badge rebuilds only when the count changes,
    // not on every loading flag, filter change or saved item (R18).
    final count = context.select<CollectionNotifier, int>(
      (collection) => collection.bookCount,
    );

    return Badge.count(count: count, isLabelVisible: count > 0, child: child);
  }
}
