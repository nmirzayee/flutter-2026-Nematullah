import 'package:material_ui/material_ui.dart';

import 'empty_view.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// Picks one of the four states - loading, error with Retry, empty with an
/// action, data - for both lists (R21).
class AsyncStateView extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.isEmpty,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.emptyActionLabel,
    required this.onEmptyAction,
    required this.child,
    this.errorTitle = 'Something went wrong',
    this.emptyIcon = Icons.inbox_outlined,
  });

  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final bool isEmpty;
  final String emptyTitle;
  final String emptyMessage;
  final String emptyActionLabel;
  final VoidCallback onEmptyAction;
  final Widget child;
  final String errorTitle;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const LoadingView();

    final message = errorMessage;

    if (message != null) {
      return ErrorView(title: errorTitle, message: message, onRetry: onRetry);
    }

    if (isEmpty) {
      return EmptyView(
        icon: emptyIcon,
        title: emptyTitle,
        message: emptyMessage,
        actionLabel: emptyActionLabel,
        onAction: onEmptyAction,
      );
    }

    return child;
  }
}
