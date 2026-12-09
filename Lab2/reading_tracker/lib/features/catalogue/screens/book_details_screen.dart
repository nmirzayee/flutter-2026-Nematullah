import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/open_library_repository.dart';
import '../models/catalogue_book_model.dart';
import '../state/book_details_notifier.dart';
import '../widgets/book_details_view.dart';

/// Everything about one work. The notifier lives as long as this route:
/// when the user pops during a load, it is disposed and the late answer is
/// ignored (R12).
class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({super.key, required this.book});

  final CatalogueBookModel book;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final notifier = BookDetailsNotifier(
          context.read<OpenLibraryRepository>(),
          book.id,
        );
        unawaited(notifier.load());
        return notifier;
      },
      child: BookDetailsView(book: book),
    );
  }
}
