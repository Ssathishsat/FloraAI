import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flora_ai/main.dart';

void main() {
  testWidgets('App starts and shows splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FloraAIApp()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('FloraAI'), findsWidgets);
    // Advance past the splash navigation timer so no timer stays pending
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Splash screen contains eco icon', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FloraAIApp()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byIcon(Icons.eco), findsWidgets);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 100));
  });
}
