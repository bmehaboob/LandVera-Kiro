// Basic Flutter widget test for LandVera app.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:landvera/main.dart';

void main() {
  testWidgets('LandVera app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: LandVeraApp(),
      ),
    );

    // Verify that the app title is displayed.
    expect(find.text('LandVera'), findsOneWidget);

    // Verify that the welcome message is displayed.
    expect(find.text('Welcome to LandVera'), findsOneWidget);
    expect(find.text('Land Verified Era'), findsOneWidget);

    // Verify that the landscape icon is displayed.
    expect(find.byIcon(Icons.landscape), findsOneWidget);
  });
}
