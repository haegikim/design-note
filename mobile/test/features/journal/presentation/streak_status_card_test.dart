import 'package:design_note/features/journal/presentation/widgets/streak_status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows weekly count and compliant status', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StreakStatusCard(
            streak: StreakStatus(
              weeklyCount: 4,
              consecutiveMisses: 0,
              isCompliant: true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Streak status'), findsOneWidget);
    expect(find.text('On track'), findsOneWidget);
    expect(find.text('Weekly entries: 4/4'), findsOneWidget);
    expect(find.text('Consecutive misses: 0'), findsOneWidget);
  });

  testWidgets('shows needs attention when non-compliant', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StreakStatusCard(
            streak: StreakStatus(
              weeklyCount: 2,
              consecutiveMisses: 4,
              isCompliant: false,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Needs attention'), findsOneWidget);
    expect(find.text('Weekly entries: 2/4'), findsOneWidget);
    expect(find.text('Consecutive misses: 4'), findsOneWidget);
  });
}

