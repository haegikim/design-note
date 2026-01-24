import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:design_note/features/explore/presentation/explore_screen.dart';
import 'package:design_note/features/explore/domain/place.dart';
import 'package:design_note/features/explore/data/places_repository.dart';

class MockPlacesRepository extends Mock implements PlacesRepository {}

void main() {
  late MockPlacesRepository mockRepository;

  setUp(() {
    mockRepository = MockPlacesRepository();
  });

  testWidgets('ExploreScreen shows loading indicator then places list', (tester) async {
    final places = [
      Place(id: '1', name: 'Cool Spot', address: 'Downtown', category: 'Art', lat: 1.0, lng: 1.0),
    ];

    when(() => mockRepository.searchPlaces(any(), any()))
        .thenAnswer((_) async => places);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesRepositoryProvider.overrideWithValue(mockRepository),
        ],
        child: const MaterialApp(home: ExploreScreen()),
      ),
    );

    // Initial load
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for future
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Cool Spot'), findsOneWidget);
    expect(find.text('Art • Downtown'), findsOneWidget);

    // Tap to ensure coverage of onTap callback
    await tester.tap(find.text('Cool Spot'));
    await tester.pump();
  });
  
  testWidgets('ExploreScreen shows error message when fails', (tester) async {
    when(() => mockRepository.searchPlaces(any(), any()))
        .thenThrow(Exception('Failed to load'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesRepositoryProvider.overrideWithValue(mockRepository),
        ],
        child: const MaterialApp(home: ExploreScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('Error: Exception: Failed to load'), findsOneWidget);
  });
}
