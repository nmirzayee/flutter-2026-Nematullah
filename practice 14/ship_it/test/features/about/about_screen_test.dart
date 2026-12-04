import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:users_api/features/about/about_screen.dart';

void main() {
  testWidgets('shows version, build number, mode, env and host', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'Users',
      packageName: 'kz.nematullah.users',
      version: '1.0.1',
      buildNumber: '2',
      buildSignature: '',
    );

    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    await tester.pumpAndSettle();

    expect(
      find.text('1.0.1 (2) · debug · local · jsonplaceholder.typicode.com'),
      findsOneWidget,
    );
    expect(find.text('Open-source licences'), findsOneWidget);
  });
}
