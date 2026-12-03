import 'package:flutter_test/flutter_test.dart';

import 'package:sample_project/app.dart';

void main() {
  testWidgets('Eventra login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const EventraApp());
    await tester.pumpAndSettle();

    expect(find.text('EVENTRA'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
  });
}
