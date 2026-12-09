import 'package:material_ui/material_ui.dart';

import '../models/catalogue_book_model.dart';
import '../screens/book_details_screen.dart';
import 'catalogue_book_card.dart';

/// A list on phones, a grid from 600 px wide (R27).
class CatalogueResults extends StatelessWidget {
  const CatalogueResults({super.key, required this.books});

  final List<CatalogueBookModel> books;

  static const double gridBreakpoint = 600;

  void _open(BuildContext context, CatalogueBookModel book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BookDetailsScreen(book: book)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= gridBreakpoint) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: constraints.maxWidth >= 1000 ? 3 : 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 150,
            ),
            itemCount: books.length,
            itemBuilder: (context, index) => CatalogueBookCard(
              book: books[index],
              onTap: () => _open(context, books[index]),
            ),
          );
        }

        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: books.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) => CatalogueBookCard(
            book: books[index],
            onTap: () => _open(context, books[index]),
          ),
        );
      },
    );
  }
}
