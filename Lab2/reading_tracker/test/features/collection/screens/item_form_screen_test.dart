import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/widgets/submit_button.dart';
import 'package:reading_tracker/features/catalogue/data/fake_open_library_repository.dart';
import 'package:reading_tracker/features/collection/data/fake_collection_repository.dart';
import 'package:reading_tracker/features/collection/models/reading_item_model.dart';
import 'package:reading_tracker/features/collection/screens/item_form_screen.dart';
import 'package:reading_tracker/features/collection/state/collection_notifier.dart';

/// A host page that opens the form and prints what the form popped with.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  String _result = 'none';

  Future<void> _open() async {
    final saved = await Navigator.of(context).push<ReadingItemModel>(
      MaterialPageRoute(
        builder: (_) => ItemFormScreen(
          catalogueBook: FakeOpenLibraryRepository.books[1],
        ),
      ),
    );

    if (!mounted) return;
    setState(() => _result = saved == null ? 'null' : 'saved ${saved.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Text('result: $_result'),
          TextButton(onPressed: _open, child: const Text('open')),
        ],
      ),
    );
  }
}

void main() {
  Future<void> openForm(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CollectionNotifier(FakeCollectionRepository()),
        child: const MaterialApp(home: _Host()),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> pressBack(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  testWidgets('a clean form leaves without asking and returns null', (
    tester,
  ) async {
    await openForm(tester);
    await pressBack(tester);

    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('result: null'), findsOneWidget);
  });

  testWidgets('a dirty form asks before leaving', (tester) async {
    await openForm(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Total pages'), '310');
    await pressBack(tester);

    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('result: null'), findsOneWidget);
  });

  testWidgets('Save never asks and returns the saved item', (tester) async {
    await openForm(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Total pages'), '310');

    await tester.ensureVisible(find.byType(SubmitButton));
    await tester.tap(find.byType(SubmitButton));
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('result: saved fake-1'), findsOneWidget);
  });

  testWidgets('validators show the error beside the field', (tester) async {
    await openForm(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Total pages'), '10');
    await tester.enterText(find.widgetWithText(TextFormField, 'Pages read'), '50');
    await tester.ensureVisible(find.byType(SubmitButton));
    await tester.tap(find.byType(SubmitButton));
    await tester.pumpAndSettle();

    expect(find.text('More than the total.'), findsOneWidget);
    expect(find.text('result: none'), findsNothing); // still on the form
  });
}
