import 'package:flutter/material.dart';

class StreakStatus {
  final int weeklyCount;
  final int consecutiveMisses;
  final bool isCompliant;

  const StreakStatus({
    required this.weeklyCount,
    required this.consecutiveMisses,
    required this.isCompliant,
  });
}

class StreakStatusCard extends StatelessWidget {
  final StreakStatus streak;

  const StreakStatusCard({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    final color = streak.isCompliant ? Colors.green.shade700 : Colors.orange.shade800;
    final title = streak.isCompliant ? 'On track' : 'Needs attention';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Streak status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.w700, color: color),
            ),
            const SizedBox(height: 6),
            Text('Weekly entries: ${streak.weeklyCount}/4'),
            Text('Consecutive misses: ${streak.consecutiveMisses}'),
          ],
        ),
      ),
    );
  }
}

