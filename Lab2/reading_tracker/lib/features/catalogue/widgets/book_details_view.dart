import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../models/catalogue_book_model.dart';
import '../state/book_details_notifier.dart';
import 'book_details_body.dart';

/// Loading, error with Retry, or the data of one work.
class BookDetailsView extends StatelessWidget {
  const BookDetailsView({super.key, required this.book});

  final CatalogueBookModel book;

  String _errorText(ApiException error) {
    return switch (error) {
      NoConnectionException() => 'No connection. Check the network.',
      UnauthorizedException() => 'The catalogue refused the request.',
      NotFoundException() => 'Open Library has no page for this book.',
      ClientRequestException(:final statusCode) =>
        'The request was rejected ($statusCode).',
      ServerException(:final statusCode) =>
        'Open Library is having trouble ($statusCode).',
      BadResponseException() => 'Open Library sent data we cannot read.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final details = context.watch<BookDetailsNotifier>();
    final error = details.error;
    final data = details.details;

    final Widget body;

    if (details.isLoading) {
      body = const LoadingView();
    } else if (error != null) {
      body = ErrorView(
        title: 'Could not load the book',
        message: _errorText(error),
        onRetry: details.load,
      );
    } else if (data == null) {
      body = const LoadingView();
    } else {
      body = BookDetailsBody(book: book, details: data);
    }

    return Scaffold(
      appBar: AppBar(title: Text(book.title, overflow: TextOverflow.ellipsis)),
      body: body,
    );
  }
}
