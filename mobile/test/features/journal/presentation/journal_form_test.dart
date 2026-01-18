import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:design_note/features/journal/presentation/journal_form_screen.dart';

void main() {
  group('JournalFormScreen Validation', () {
    testWidgets('render all mandatory critique fields', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: JournalFormScreen())));

      expect(find.text('Good Points'), findsOneWidget);
      expect(find.text('Bad Points'), findsOneWidget);
      expect(find.text('Proposed Changes'), findsOneWidget);
    });

    testWidgets('submit button is disabled when fields are empty', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: JournalFormScreen())));

      // Find the submit button
      final submitButton = find.widgetWithText(ElevatedButton, 'Save Entry');
      expect(submitButton, findsOneWidget);

      // Verify it is disabled
      final button = tester.widget<ElevatedButton>(submitButton);
      expect(button.onPressed, isNull, reason: "Button should be disabled when form is incomplete");
    });

    testWidgets('submit button is enabled when all 3 fields are filled', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: JournalFormScreen())));

      // Enter text into "Good"
      await tester.enterText(find.byKey(const Key('field_good')), 'The ergonomics are great.');
      await tester.pump();
      
      // Submit should still be disabled
      expect(tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save Entry')).onPressed, isNull);

      // Enter text into "Bad"
      await tester.enterText(find.byKey(const Key('field_bad')), 'The material feels cheap.');
      await tester.pump();

      // Submit should still be disabled
      expect(tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save Entry')).onPressed, isNull);

      // Enter text into "Proposed Change"
      await tester.enterText(find.byKey(const Key('field_change')), 'Use aluminum instead of plastic.');
      await tester.pump();

      // Verify it is now enabled
      final button = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save Entry'));
      expect(button.onPressed, isNotNull, reason: "Button should be enabled when all fields are filled");
    });
  });
}
