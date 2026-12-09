import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/data/fake_open_library_repository.dart';
import 'package:reading_tracker/features/catalogue/screens/catalogue_screen.dart';
import 'package:reading_tracker/features/catalogue/state/catalogue_notifier.dart';

Widget _app(FakeOpenLibraryRepository repository) {
  return ChangeNotifierProvider(
    create: (_) => CatalogueNotifier(repository),
    child: const MaterialApp(home: CatalogueScreen()),
  );
}

void main() {
  testWidgets('offline: error state with Retry, Retry loads the data', (
    tester,
  ) async {
    final repository = FakeOpenLibraryRepository(
      failWith: const NoConnectionException(),
    );

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('No connection'), findsNothing);
    expect(find.text('The Hobbit'), findsOneWidget);
  });

  testWidgets('a 503 shows the status in the error text', (tester) async {
    final repository = FakeOpenLibraryRepository(
      failWith: const ServerException(statusCode: 503, message: 'down'),
    );

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    expect(find.textContaining('503'), findsOneWidget);
  });

  testWidgets('empty: a sentence and an action', (tester) async {
    await tester.pumpWidget(_app(FakeOpenLibraryRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('No books found'), findsOneWidget);
    expect(find.text('Show fantasy books'), findsOneWidget);
  });

  testWidgets('a grid from 600 px wide, a list below', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(FakeOpenLibraryRepository()));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsNothing);

    tester.view.physicalSize = const Size(900, 800);
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
  });
}
