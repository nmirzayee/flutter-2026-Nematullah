import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/data/fake_open_library_repository.dart';
import 'package:reading_tracker/features/catalogue/state/book_details_notifier.dart';

void main() {
  test('data: loads the details of one work', () async {
    final notifier = BookDetailsNotifier(
      FakeOpenLibraryRepository(),
      '/works/OL27482W',
    );

    await notifier.load();

    expect(notifier.details?.title, 'The Hobbit');
    expect(notifier.error, isNull);
  });

  test('NoConnection: keeps the error for the Retry view', () async {
    final notifier = BookDetailsNotifier(
      FakeOpenLibraryRepository(failWith: const NoConnectionException()),
      '/works/OL27482W',
    );

    await notifier.load();

    expect(notifier.details, isNull);
    expect(notifier.error, isA<NoConnectionException>());
  });

  test('an answer after dispose is ignored, nothing throws (R12)', () async {
    final notifier = BookDetailsNotifier(
      FakeOpenLibraryRepository(delay: const Duration(milliseconds: 20)),
      '/works/OL27482W',
    );

    final loading = notifier.load();
    notifier.dispose(); // the user popped the screen mid-flight

    await expectLater(loading, completes);
  });
}
