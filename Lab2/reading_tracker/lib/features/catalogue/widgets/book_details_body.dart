import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/book_cover.dart';
import '../models/catalogue_book_details_model.dart';
import '../models/catalogue_book_model.dart';
import 'add_to_shelf_button.dart';
import 'info_row.dart';
import 'open_in_browser_button.dart';

/// The data state of the detail screen; the nested description object and
/// the subjects list are rendered here.
class BookDetailsBody extends StatelessWidget {
  const BookDetailsBody({super.key, required this.book, required this.details});

  final CatalogueBookModel book;
  final CatalogueBookDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final year = book.firstPublishYear;
    final editions = book.editionCount;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(child: BookCover(url: book.coverUrl, width: 150, height: 220)),
        const SizedBox(height: 20),
        Text(details.title, style: textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(book.authorDisplay, style: textTheme.titleMedium),
        const Divider(height: 32),
        if (year != null) InfoRow(label: 'First published', value: '$year'),
        if (editions != null) InfoRow(label: 'Editions', value: '$editions'),
        const SizedBox(height: 16),
        Text('Description', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(details.description?.value ?? 'No description available.'),
        if (details.subjects.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Subjects', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final subject in details.subjects.take(12))
                Chip(label: Text(subject)),
            ],
          ),
        ],
        const SizedBox(height: 24),
        AddToShelfButton(book: book),
        const SizedBox(height: 12),
        OpenInBrowserButton(workId: book.workId),
      ],
    );
  }
}
