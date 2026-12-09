import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../collection/models/reading_item_model.dart';
import '../../collection/screens/item_form_screen.dart';
import '../../collection/state/collection_notifier.dart';
import '../models/catalogue_book_model.dart';

/// "Add to my shelf" - opens the form; disabled if the book is already there.
class AddToShelfButton extends StatelessWidget {
  const AddToShelfButton({super.key, required this.book});

  final CatalogueBookModel book;

  Future<void> _add(BuildContext context) async {
    final saved = await Navigator.of(context).push<ReadingItemModel>(
      MaterialPageRoute(builder: (_) => ItemFormScreen(catalogueBook: book)),
    );

    // The form returns the saved item; null means the user backed out.
    if (saved == null || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${saved.title}" is on your shelf.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // select: only this button rebuilds when the shelf changes.
    final onShelf = context.select<CollectionNotifier, bool>(
      (collection) => collection.containsBook(book.id),
    );

    return FilledButton.icon(
      onPressed: onShelf ? null : () => _add(context),
      icon: Icon(onShelf ? Icons.check : Icons.library_add),
      label: Text(onShelf ? 'Already on your shelf' : 'Add to my shelf'),
    );
  }
}
