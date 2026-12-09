import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:warmup2_list/main.dart';

void main() {
  test('fail → Failed, then retry → Loaded', () async {
    final repo = FakeItemRepository(failNext: true, delay: Duration.zero);
    final model = ItemsModel(repo);

    await model.load();
    expect(model.state, isA<Failed>());

    await model.load();
    expect(model.state, isA<Loaded>());
    expect((model.state as Loaded).items, hasLength(20));
  });

  test('empty list → Empty', () async {
    final model =
        ItemsModel(FakeItemRepository(empty: true, delay: Duration.zero));
    await model.load();
    expect(model.state, isA<Empty>());
  });

  testWidgets('error shows Retry, Retry shows data', (tester) async {
    final repo = FakeItemRepository(failNext: true, delay: Duration.zero);
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => ItemsModel(repo)..load(),
      child: ListApp(repository: repo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Movie night #1'), findsOneWidget);
  });
}
