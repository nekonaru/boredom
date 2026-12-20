import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/share_card.dart';
import 'accessible.dart';

/// Weekly recap strip shown on Home: missions completed, XP earned,
/// and current streak, so progress is visible without opening Stats.
class WeeklySummaryStrip extends StatelessWidget {
  const WeeklySummaryStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final summary = context.select<BoredomProvider, ({int missions, int xp})>(
      (p) => p.last7DaysSummary,
    );
    final streak = context
        .select<BoredomProvider, UserProgress>((p) => p.progress)
        .streakDays;
    // Outcome-based line: what actually happened, not just what was opened.
    final history = context.select<BoredomProvider, List<CompletedMission>>(
      (p) => p.history,
    );
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final realThisWeek = history
        .where(
          (e) =>
              e.outcome != MissionOutcome.skipped &&
              e.completedAt.isAfter(weekAgo),
        )
        .length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.weeklySummary,
                  style: TextStyle(
                    color: pal.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              // The week becomes an artifact the user can send to a friend.
              AccessibleIconButton(
                icon: Icons.ios_share,
                color: pal.textSecondary,
                tooltip: s.shareWeekly,
                onPressed: () async {
                  await ShareCard.shareText(
                    s.weeklyShareText(
                      realThisWeek,
                      summary.missions,
                      summary.xp,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _Metric(
                icon: Icons.gps_fixed,
                value: '${summary.missions}',
                label: s.missionsWord,
                color: pal.accentText,
              ),
              const SizedBox(width: 18),
              _Metric(
                icon: Icons.bolt,
                value: '+${summary.xp}',
                label: 'XP',
                color: pal.success,
              ),
              const SizedBox(width: 18),
              _Metric(
                icon: Icons.local_fire_department_outlined,
                value: '$streak',
                label: s.days(streak),
                color: pal.warning,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            s.realThingsThisWeek(realThisWeek),
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _Metric({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: pal.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
