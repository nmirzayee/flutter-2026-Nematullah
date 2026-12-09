import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/async_state_view.dart';
import '../state/catalogue_notifier.dart';
import '../widgets/catalogue_results.dart';
import '../widgets/catalogue_search_field.dart';
import '../widgets/stale_banner.dart';

/// Catalogue list: search through the API, pull to refresh, four states and
/// a stale banner when offline (R21, R22, R30).
class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Never start a Future in build(): the first search runs once, here.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final catalogue = context.read<CatalogueNotifier>();
      if (catalogue.hasSearched) return;

      _searchController.text = CatalogueNotifier.defaultQuery;
      unawaited(catalogue.search(CatalogueNotifier.defaultQuery));
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) {
    FocusScope.of(context).unfocus();
    unawaited(context.read<CatalogueNotifier>().search(query));
  }

  void _searchDefault() {
    _searchController.text = CatalogueNotifier.defaultQuery;
    _search(CatalogueNotifier.defaultQuery);
  }

  /// Exhaustive: no default branch (R6).
  String _errorText(ApiException error) {
    return switch (error) {
      NoConnectionException() =>
        'You are offline and nothing is saved for this search yet.',
      UnauthorizedException() => 'The catalogue refused the request.',
      NotFoundException() => 'The catalogue could not find this page.',
      ClientRequestException(:final statusCode) =>
        'The search was rejected ($statusCode).',
      ServerException(:final statusCode) =>
        'Open Library is having trouble ($statusCode). Try again later.',
      BadResponseException() => 'Open Library sent data we cannot read.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueNotifier>();
    final error = catalogue.error;
    final savedAt = catalogue.savedAt;

    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue')),
      body: Column(
        children: [
          CatalogueSearchField(
            controller: _searchController,
            onSubmitted: _search,
          ),
          if (catalogue.isLoading && catalogue.books.isNotEmpty)
            const LinearProgressIndicator(),
          if (catalogue.isStale && savedAt != null)
            StaleBanner(savedAt: savedAt, onRetry: catalogue.refresh),
          Expanded(
            child: RefreshIndicator(
              onRefresh: catalogue.refresh,
              child: AsyncStateView(
                isLoading: catalogue.isLoading && catalogue.books.isEmpty,
                errorMessage: error == null ? null : _errorText(error),
                errorTitle: error is NoConnectionException
                    ? 'No connection'
                    : 'Something went wrong',
                onRetry: catalogue.refresh,
                isEmpty: catalogue.books.isEmpty,
                emptyIcon: Icons.menu_book_outlined,
                emptyTitle: 'No books found',
                emptyMessage: 'Nothing matches "${catalogue.query}".',
                emptyActionLabel: 'Show ${CatalogueNotifier.defaultQuery} books',
                onEmptyAction: _searchDefault,
                child: CatalogueResults(books: catalogue.books),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
