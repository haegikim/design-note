import 'package:flutter_test/flutter_test.dart';
import 'package:design_note/features/journal/domain/streak_calculator.dart';

void main() {
  group('StreakCalculator', () {
    final calculator = StreakCalculator();

    test('is compliant when 4 entries in a week and no long gaps', () {
      final entries = {
        DateTime(2026, 1, 12), // Mon
        DateTime(2026, 1, 13), // Tue
        DateTime(2026, 1, 15), // Thu
        DateTime(2026, 1, 17), // Sat
      };
      expect(calculator.isWeekCompliant(entries, DateTime(2026, 1, 12)), isTrue);
    });

    test('is NOT compliant when only 3 entries in a week', () {
      final entries = {
        DateTime(2026, 1, 12), // Mon
        DateTime(2026, 1, 13), // Tue
        DateTime(2026, 1, 14), // Wed
      };
      expect(calculator.isWeekCompliant(entries, DateTime(2026, 1, 12)), isFalse);
    });

    test('is NOT compliant when 4 consecutive days missed', () {
      final entries = {
        DateTime(2026, 1, 12), // Mon
        DateTime(2026, 1, 17), // Sat
        DateTime(2026, 1, 18), // Sun
        // Gap: Tue, Wed, Thu, Fri (4 days)
      };
      // Even if they have more entries later, they broke the consecutive rule
      // Wait, if they have 4 entries in total but a 4-day gap?
      // "3 days in a row" grace means 4th day is a fail.
      expect(calculator.hasConsecutiveViolation(entries, DateTime(2026, 1, 12), DateTime(2026, 1, 18)), isTrue);
    });

    test('is compliant when 3 consecutive days missed but 4 entries total', () {
      final entries = {
        DateTime(2026, 1, 12), // Mon
        DateTime(2026, 1, 16), // Fri
        DateTime(2026, 1, 17), // Sat
        DateTime(2026, 1, 18), // Sun
        // Gap: Tue, Wed, Thu (3 days)
      };
      expect(calculator.hasConsecutiveViolation(entries, DateTime(2026, 1, 12), DateTime(2026, 1, 18)), isFalse);
      expect(calculator.isWeekCompliant(entries, DateTime(2026, 1, 12)), isTrue);
    });
  });
}
