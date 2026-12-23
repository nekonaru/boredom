import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/share_card.dart';
import '../widgets/kit.dart';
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(s.weeklySummary, style: AppKit.microLabel(context)),
            ),
            // The week becomes an artifact the user can send to a friend.
            AccessibleIconButton(
              icon: Icons.ios_share,
              color: pal.textSecondary,
              tooltip: s.shareWeekly,
              onPressed: () async {
                await ShareCard.shareText(
                  s.weeklyShareText(realThisWeek, summary.missions, summary.xp),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: AppKit.md),
        Row(
          children: [
            _Metric(
              icon: Icons.gps_fixed,
              value: '${summary.missions}',
              label: s.missionsWord,
              color: pal.accentText,
            ),
            _Rule(color: pal.hairline),
            _Metric(
              icon: Icons.bolt,
              value: '+${summary.xp}',
              label: 'XP',
              color: pal.success,
            ),
            _Rule(color: pal.hairline),
            _Metric(
              icon: Icons.local_fire_department_outlined,
              value: '$streak',
              label: s.days(streak),
              color: pal.warning,
            ),
          ],
        ),
        const SizedBox(height: AppKit.sm),
        Text(
          s.realThingsThisWeek(realThisWeek),
          style: TextStyle(
            color: pal.textSecondary,
            fontSize: AppKit.fsCaption,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Thin vertical rule that separates the three weekly numbers.
class _Rule extends StatelessWidget {
  final Color color;
  const _Rule({required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppKit.md),
      child: Container(width: 1, height: 34, color: color),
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
              Icon(icon, size: 15, color: color),
              const SizedBox(width: AppKit.xs),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppKit.displayStyle(
                    context,
                    size: AppKit.fsTitle,
                    weight: FontWeight.w600,
                    color: color,
                    height: 1.05,
                    letterSpacing: -0.4,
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
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsCaption,
            ),
          ),
        ],
      ),
    );
  }
}
