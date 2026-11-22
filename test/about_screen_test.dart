import 'package:digital_lifelines/screens/about/about_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('About FAQ answers expand when their questions are tapped', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Frequently Asked Questions'), findsOneWidget);
    expect(find.text('What is Digital Lifelines?'), findsOneWidget);
    expect(find.text('How does it work?'), findsOneWidget);
    expect(find.textContaining('flexible journaling app'), findsNothing);

    await tester.tap(find.text('What is Digital Lifelines?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('flexible journaling app'), findsOneWidget);

    await tester.tap(find.text('How does it work?'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Create lifelines and define fields'),
      findsOneWidget,
    );
  });
}
