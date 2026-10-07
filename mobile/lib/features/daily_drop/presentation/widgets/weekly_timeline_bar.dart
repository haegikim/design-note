import 'package:flutter/material.dart';
import '../../domain/daily_outfit.dart';

class WeeklyTimelineBar extends StatelessWidget {
  final WeeklyThemeCapsule capsule;
  final DailyOutfit selectedOutfit;
  final ValueChanged<DailyOutfit> onSelectOutfit;

  const WeeklyTimelineBar({
    super.key,
    required this.capsule,
    required this.selectedOutfit,
    required this.onSelectOutfit,
  });

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Weekly Theme Pill & Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'WEEK ${capsule.weekNumber}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  capsule.weeklyTheme.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 7-day selector strip
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final outfit = index < capsule.dailyOutfits.length ? capsule.dailyOutfits[index] : null;
              final isSelected = outfit != null && outfit.date == selectedOutfit.date;
              final isMasterLook = outfit?.isLookOfTheWeek ?? (index == 6);

              return GestureDetector(
                onTap: outfit != null ? () => onSelectOutfit(outfit) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 38,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isMasterLook ? const Color(0xFFFEF3C7) : const Color(0xFF1E293B))
                        : (isMasterLook ? const Color(0xFFFFFBEB) : const Color(0xFFF1F5F9)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? (isMasterLook ? const Color(0xFFD97706) : const Color(0xFF0F172A))
                          : (isMasterLook ? const Color(0xFFFCD34D) : const Color(0xFFE2E8F0)),
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _dayLabels[index],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? (isMasterLook ? const Color(0xFF92400E) : Colors.white)
                              : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (isMasterLook)
                        const Icon(
                          Icons.star,
                          size: 11,
                          color: Color(0xFFD97706),
                        )
                      else
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
