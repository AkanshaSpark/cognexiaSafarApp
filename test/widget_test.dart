import 'package:flutter_test/flutter_test.dart';

import 'package:cognexiai_safar/main.dart';

void main() {
  testWidgets('app starts on the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const CognexiaiSafarApp());

    expect(find.text('Cognexia Safar'), findsOneWidget);
  });
}
