import 'package:digital_lifelines/screens/home/data_discovery_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Start discovering opens timeline selection directly', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DataDiscoveryScreen()));
    expect(find.text('Backfill photo coordinates (dev)'), findsNothing);

    await tester.tap(find.text('Start discovering'));
    await tester.pumpAndSettle();

    expect(find.text('Data Discovery Mode'), findsOneWidget);
    expect(find.text('Here is the list of timelines'), findsOneWidget);
    expect(
      find.text('Search for other lifelines to connect with.'),
      findsNothing,
    );
  });
}
