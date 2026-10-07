import 'dart:io';

import 'package:design_note/core/providers.dart';
import 'package:design_note/features/explore/data/places_repository.dart';
import 'package:design_note/features/explore/domain/place.dart';
import 'package:design_note/features/explore/presentation/explore_screen.dart';
import 'package:design_note/features/journal/data/journal_repository.dart';
import 'package:design_note/features/journal/presentation/journal_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockJournalRepository extends Mock implements JournalRepository {}

class _MockPlacesRepository extends Mock implements PlacesRepository {}

void main() {
  final phase = const String.fromEnvironment('PHASE', defaultValue: 'phase-fashion');


  setUpAll(() {
    final outputDir = Directory('output/playwright/$phase');
    outputDir.createSync(recursive: true);
  });

  testWidgets('phase exit snapshot - journal', (tester) async {
    final mockRepository = _MockJournalRepository();
    when(
      () => mockRepository.saveEntry(
        entryDate: any(named: 'entryDate'),
        good: any(named: 'good'),
        bad: any(named: 'bad'),
        change: any(named: 'change'),
      ),
    ).thenAnswer((_) async {});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          journalRepositoryProvider.overrideWithValue(mockRepository),
        ],
        child: const MaterialApp(home: JournalFormScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../../output/playwright/$phase/mobile.png'),
    );
  });

  testWidgets('phase exit snapshot - explore', (tester) async {
    final mockRepository = _MockPlacesRepository();
    when(() => mockRepository.searchPlaces(any(), any())).thenAnswer(
      (_) async => [
        Place(
          id: '1',
          name: 'Pilot Spot',
          address: 'Seoul',
          category: 'Architecture',
          lat: 37.5665,
          lng: 126.9780,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesRepositoryProvider.overrideWithValue(mockRepository),
        ],
        child: const MaterialApp(home: ExploreScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../../output/playwright/$phase/desktop.png'),
    );
  });
}
