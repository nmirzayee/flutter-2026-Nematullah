import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:warmup1_counter/main.dart';

void main() {
  test('CounterModel notifies on every change', () {
    final model = CounterModel();
    var notified = 0;
    model.addListener(() => notified++);

    model.increment();
    model.increment();
    model.decrement();

    expect(model.count, 1);
    expect(notified, 3);
  });

  testWidgets('both screens show and change the same count', (tester) async {
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => CounterModel(),
      child: const CounterApp(),
    ));

    await tester.tap(find.byKey(const Key('homeIncrement')));
    await tester.tap(find.byKey(const Key('homeIncrement')));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Open second screen'));
    await tester.pumpAndSettle();
    expect(find.text('Same count: 2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('detailDecrement')));
    await tester.pump();
    expect(find.text('Same count: 1'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });
}
