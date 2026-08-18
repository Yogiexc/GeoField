
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:geofield/main.dart';

void main() {
  testWidgets('App compiles and shows login screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: GeoFieldApp()));

    // Verify that the login screen is displayed by finding a widget specific to it
    // Wait for any animations to complete
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
