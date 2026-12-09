import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/book_cover.dart';
import '../models/catalogue_book_model.dart';

class CatalogueBookCard extends StatelessWidget {
  const CatalogueBookCard({super.key, required this.book, required this.onTap});

  final CatalogueBookModel book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final year = book.firstPublishYear;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(url: book.coverUrl, width: 70, height: 100),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.authorDisplay,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (year != null) ...[
                      const SizedBox(height: 4),
                      Text('First published $year', style: textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
