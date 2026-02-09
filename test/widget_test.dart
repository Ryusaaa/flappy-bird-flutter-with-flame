// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_client/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FlappyBirdApp());

    // Verify that the main menu is displayed
    expect(find.text('FLAPPY\nBIRD'), findsOneWidget);
    expect(find.text('SINGLE PLAYER'), findsOneWidget);
    expect(find.text('MULTIPLAYER'), findsOneWidget);
  });
}
