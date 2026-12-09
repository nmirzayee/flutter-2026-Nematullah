import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/collection/data/fake_collection_repository.dart';
import 'package:reading_tracker/features/collection/screens/collection_screen.dart';
import 'package:reading_tracker/features/collection/state/collection_notifier.dart';

Widget _app(FakeCollectionRepository repository, {VoidCallback? onBrowse}) {
  return ChangeNotifierProvider(
    create: (_) => CollectionNotifier(repository),
    child: MaterialApp(
      home: CollectionScreen(onBrowseCatalogue: onBrowse ?? () {}),
    ),
  );
}

void main() {
  testWidgets('offline: error state with Retry, Retry loads the shelf', (
    tester,
  ) async {
    final repository = FakeCollectionRepository.demo()
      ..failWith = const NoConnectionException();

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.textContaining('No connection'), findsOneWidget);

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('The Hobbit'), findsOneWidget);
    expect(find.text('The Great Gatsby'), findsOneWidget);
  });

  testWidgets('empty: a sentence and an action that opens the catalogue', (
    tester,
  ) async {
    var browsed = false;

    await tester.pumpWidget(
      _app(FakeCollectionRepository(), onBrowse: () => browsed = true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your shelf is empty'), findsOneWidget);
    await tester.tap(find.text('Browse the catalogue'));
    expect(browsed, isTrue);
  });

  testWidgets('delete asks first; Cancel keeps the book', (tester) async {
    await tester.pumpWidget(_app(FakeCollectionRepository.demo()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Book actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Remove this book?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('The Great Gatsby'), findsOneWidget);
    expect(find.text('The Hobbit'), findsOneWidget);
  });
}
