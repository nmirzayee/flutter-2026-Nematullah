import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/async_state_view.dart';
import '../models/reading_item_model.dart';
import '../state/collection_notifier.dart';
import '../widgets/collection_list.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/status_filter_bar.dart';
import 'item_form_screen.dart';

/// The user's shelf from the CRUD backend: four states, filter, edit and
/// delete (R21, R23).
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key, required this.onBrowseCatalogue});

  /// The empty state's action: switch to the catalogue tab.
  final VoidCallback onBrowseCatalogue;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final collection = context.read<CollectionNotifier>();
      if (!collection.hasLoaded) unawaited(collection.loadBooks());
    });
  }

  /// Exhaustive: no default branch (R6).
  String _errorText(ApiException error) {
    return switch (error) {
      NoConnectionException() => 'No connection. Your shelf is on the server.',
      UnauthorizedException() => 'Your session has ended. Sign in again.',
      NotFoundException() => 'That book is no longer on the server.',
      ClientRequestException(:final statusCode) =>
        'The server rejected the request ($statusCode).',
      ServerException(:final statusCode) =>
        'The server is having trouble ($statusCode). Try again later.',
      BadResponseException(:final message) =>
        'The server sent data we cannot read: $message',
    };
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _edit(ReadingItemModel item) async {
    final saved = await Navigator.of(context).push<ReadingItemModel>(
      MaterialPageRoute(builder: (_) => ItemFormScreen(initialItem: item)),
    );

    if (saved == null || !mounted) return;

    _showMessage('Saved "${saved.title}".');
  }

  Future<void> _delete(ReadingItemModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDeleteDialog(title: item.title),
    );

    if (confirmed != true || !mounted) return;

    final collection = context.read<CollectionNotifier>();
    final deleted = await collection.deleteBook(item.id);

    if (!mounted) return;

    final error = collection.actionError;
    _showMessage(
      deleted
          ? 'Removed "${item.title}".'
          : 'Not removed. ${error == null ? '' : _errorText(error)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionNotifier>();
    final error = collection.error;

    return Scaffold(
      appBar: AppBar(title: const Text('My shelf')),
      body: Column(
        children: [
          StatusFilterBar(
            selected: collection.statusFilter,
            onSelected: collection.setStatusFilter,
          ),
          if (collection.isMutating) const LinearProgressIndicator(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: collection.loadBooks,
              child: AsyncStateView(
                isLoading: collection.isLoading && collection.items.isEmpty,
                errorMessage: error == null ? null : _errorText(error),
                onRetry: collection.loadBooks,
                isEmpty: collection.items.isEmpty,
                emptyIcon: Icons.library_books_outlined,
                emptyTitle: 'Your shelf is empty',
                emptyMessage: 'Find a book in the catalogue and add it here.',
                emptyActionLabel: 'Browse the catalogue',
                onEmptyAction: widget.onBrowseCatalogue,
                child: CollectionList(
                  items: collection.visibleItems,
                  isBusy: collection.isMutating,
                  onEdit: _edit,
                  onDelete: _delete,
                  onClearFilter: () => collection.setStatusFilter(null),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
