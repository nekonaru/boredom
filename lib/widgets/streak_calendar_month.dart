import 'package:flutter/material.dart';

import '../providers/theme_provider.dart';
import '../widgets/kit.dart';

/// A single month of the streak calendar. Days with at least one completion
/// are tinted with the active accent; other days stay neutral.
class StreakCalendarMonth extends StatelessWidget {
  const StreakCalendarMonth({
    super.key,
    required this.counts,
    required this.month,
  });

  final Map<DateTime, int> counts;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1; // Monday first.
    final byDay = <int, int>{};
    counts.forEach((date, count) {
      if (date.year == month.year && date.month == month.month) {
        byDay[date.day] = (byDay[date.day] ?? 0) + count;
      }
    });

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 7,
      mainAxisSpacing: AppKit.sm,
      crossAxisSpacing: AppKit.sm,
      children: [
        for (var i = 0; i < leading; i++) const SizedBox.shrink(),
        for (var day = 1; day <= daysInMonth; day++)
          _dayCell(context, day, byDay[day] ?? 0),
      ],
    );
  }

  Widget _dayCell(BuildContext context, int day, int count) {
    final pal = context.palette;
    final active = count > 0;
    return Semantics(
      container: true,
      label: active ? 'Day $day, $count completions' : 'Day $day',
      child: Container(
        decoration: BoxDecoration(
          color: active
              ? pal.accent.withValues(alpha: 0.22)
              : pal.emptyBar.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? pal.accent : pal.textSecondary.withValues(alpha: 0.15),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                color: active ? pal.accentText : pal.textSecondary,
                fontSize: 11,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (active)
              Positioned(
                bottom: 2,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: pal.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
