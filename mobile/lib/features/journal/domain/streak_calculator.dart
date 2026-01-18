class StreakCalculator {
  /// Checks if the week (starting from weekStart) has at least 4 entries.
  /// weekStart should be a Monday.
  bool isWeekCompliant(Set<DateTime> entryDates, DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    final entriesInWeek = entryDates.where((date) {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      return !normalizedDate.isBefore(weekStart) && !normalizedDate.isAfter(weekEnd);
    }).length;
    
    return entriesInWeek >= 4;
  }

  /// Checks if there's any gap of 4 or more consecutive days between startDate and endDate.
  bool hasConsecutiveViolation(Set<DateTime> entryDates, DateTime startDate, DateTime endDate) {
    DateTime current = DateTime(startDate.year, startDate.month, startDate.day);
    final normalizedEntries = entryDates.map((d) => DateTime(d.year, d.month, d.day)).toSet();
    
    int consecutiveMisses = 0;
    
    while (!current.isAfter(endDate)) {
      if (normalizedEntries.contains(current)) {
        consecutiveMisses = 0;
      } else {
        consecutiveMisses++;
        if (consecutiveMisses >= 4) {
          return true;
        }
      }
      current = current.add(const Duration(days: 1));
    }
    
    return false;
  }
}
