import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:design_note/features/journal/presentation/journal_form_screen.dart';
import 'package:design_note/features/journal/data/journal_repository.dart';
import 'package:design_note/core/providers.dart';

class MockJournalRepository extends Mock implements JournalRepository {}

void main() {
  late MockJournalRepository mockRepository;

  setUp(() {
    mockRepository = MockJournalRepository();
  });

  testWidgets('JournalFormScreen submits data correctly', (tester) async {
    when(() => mockRepository.saveEntry(
          entryDate: any(named: 'entryDate'),
          good: any(named: 'good'),
          bad: any(named: 'bad'),
          change: any(named: 'change'),
        )).thenAnswer((_) async {});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          journalRepositoryProvider.overrideWithValue(mockRepository),
        ],
        child: const MaterialApp(home: JournalFormScreen()),
      ),
    );

    // Enter text
    await tester.enterText(find.byKey(const Key('field_good')), 'Good things');
    await tester.enterText(find.byKey(const Key('field_bad')), 'Bad things');
    await tester.enterText(find.byKey(const Key('field_change')), 'Changes');

    await tester.pump(); // Update state

    // Tap save (ElevatedButton)
    final buttonFinder = find.byType(ElevatedButton);
    await tester.ensureVisible(buttonFinder);
    await tester.tap(buttonFinder);
    // Or verify key if we knew it. Usually it's an icon button or FAB.
    // Let's assume there is a Save button. If prompts didn't specify button type, we guess.
    // The previous coverage pointed to lines: 
    // notifier.setSaving(true);
    // await ref.read(journalRepositoryProvider).saveEntry(...)
    
    await tester.pump(); // Start animation/processing

    // Should indicate saving (maybe a snackbar or loading state)
    // The code shows `notifier.setSaving(true)`.
    
    verify(() => mockRepository.saveEntry(
          entryDate: any(named: 'entryDate'),
          good: 'Good things',
          bad: 'Bad things',
          change: 'Changes',
        )).called(1);
        
    await tester.pump(); 
    expect(find.text('Entry Saved!'), findsOneWidget);
  });

  testWidgets('JournalFormScreen shows error message when save fails', (tester) async {
    when(() => mockRepository.saveEntry(
          entryDate: any(named: 'entryDate'),
          good: any(named: 'good'),
          bad: any(named: 'bad'),
          change: any(named: 'change'),
        )).thenThrow(Exception('Save failed'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          journalRepositoryProvider.overrideWithValue(mockRepository),
        ],
        child: const MaterialApp(home: JournalFormScreen()),
      ),
    );

    // Enter text
    await tester.enterText(find.byKey(const Key('field_good')), 'Good');
    await tester.enterText(find.byKey(const Key('field_bad')), 'Bad');
    await tester.enterText(find.byKey(const Key('field_change')), 'Change');

    await tester.pump();

    // Tap save
    final buttonFinder = find.byType(ElevatedButton);
    await tester.ensureVisible(buttonFinder);
    await tester.tap(buttonFinder);
    
    await tester.pump(); 

    expect(find.text('Error saving entry'), findsOneWidget);
  });
}
