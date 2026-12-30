import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bilzet/app.dart';

void main() {
  testWidgets('App starts with splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: BilzetApp()),
    );
    await tester.pump();
    // Splash screen shows the BILZET text
    expect(find.text('BILZET'), findsOneWidget);
  });
}
