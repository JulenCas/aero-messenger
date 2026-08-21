import 'package:aero_messenger/app/app.dart';
import 'package:aero_messenger/app/bootstrap.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('starts the UI preview without database configuration', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [backendReadyProvider.overrideWithValue(false)],
        child: const AeroApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aero Messenger'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
}
