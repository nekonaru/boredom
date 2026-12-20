import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/mission.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/day_clock.dart';
import '../services/share_card.dart';
import '../services/history_calendar.dart';
import '../widgets/streak_calendar_month.dart';
import '../utils/app_theme.dart';
import '../widgets/kit.dart';
import '../widgets/accessible.dart';
import '../widgets/category_radar.dart';
import '../widgets/activity_heatmap.dart';
import '../widgets/follow_through_ring.dart';
import '../widgets/v53_sections.dart';
import '../widgets/v81_sections.dart';
import '../widgets/weekly_chart.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final progress = context.select<BoredomProvider, UserProgress>(
      (p) => p.progress,
    );
    final weekCounts = context.select<BoredomProvider, List<int>>(
      (p) => p.last7DaysCounts,
    );
    final monthCounts = context.select<BoredomProvider, List<int>>(
      (p) => p.last30DaysCounts,
    );
    final avgXp = context.select<BoredomProvider, double>(
      (p) => p.avgXpPerActiveDay,
    );
    final bestDay = context.select<BoredomProvider, int?>(
      (p) => p.busiestWeekday,
    );
    // Both derive from `history`, which is not part of `progress`, so they
    // need their own selectors or the new cards would never update.
    final tracked = context.select<BoredomProvider, int>(
      (p) => p.trackedCompletions,
    );
    final rate = context.select<BoredomProvider, double?>(
      (p) => p.followThroughRate,
    );
    final activeDays = context.select<BoredomProvider, Set<DateTime>>(
      (p) => p.activeDaysLast35,
    );
    final history = context.select<BoredomProvider, List<CompletedMission>>(
      (p) => p.history,
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final cutoff = today.subtract(const Duration(days: 364));
    final heatCounts = <DateTime, int>{};
    for (final row in history) {
      if (row.outcome == MissionOutcome.skipped) continue;
      final day = DateTime(
        row.completedAt.year,
        row.completedAt.month,
        row.completedAt.day,
      );
      if (day.isBefore(cutoff) || day.isAfter(today)) continue;
      heatCounts[day] = (heatCounts[day] ?? 0) + 1;
    }

    final categoryCounts = progress.categoryCounts;
    final maxCount = categoryCounts.values.isEmpty
        ? 1
        : categoryCounts.values.reduce((a, b) => a > b ? a : b);

    // Every category is drawn, including chaos. Chaos Mode can roll the
    // five chaos-only missions, and those carry `category: chaos`, so
    // `categoryCounts['chaos']` really is written. Filtering them out made
    // the bars sum to less than the "missions completed" total above them.
    // (The Profile mute chips do exclude chaos, which is correct there:
    // chaos is a mode, not something to silence.)
    final sortedCategories = MissionCategory.values.toList()
      ..sort(
        (a, b) => (categoryCounts[b.name] ?? 0).compareTo(
          categoryCounts[a.name] ?? 0,
        ),
      );

    return ListenableBuilder(
      // Date-based sections must not keep showing yesterday.
      listenable: DayClock.instance,
      builder: (context, _) => SafeArea(
        child: AppKit.contentWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppKit.lg,
              AppKit.md,
              AppKit.lg,
              AppKit.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.statsTitle,
                        style: TextStyle(
                          color: pal.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    AccessibleIconButton(
                      onPressed: () async {
                        final box = context.findRenderObject() as RenderBox?;
                        final origin = box == null
                            ? null
                            : box.localToGlobal(Offset.zero) & box.size;
                        final top = sortedCategories.first;
                        await ShareCard.shareMonthly(
                          missions: progress.totalMissionsCompleted,
                          xp: progress.totalXp,
                          streak: progress.streakDays,
                          topCategory: top.labelFor(s.code),
                          code: s.code,
                          accent: pal.accent,
                          palette: pal,
                          background: pal.background,
                          origin: origin,
                        );
                      },
                      icon: Icons.ios_share,
                      color: pal.textSecondary,
                      tooltip: s.shareMonthly,
                    ),
                  ],
                ),
                const SizedBox(height: AppKit.xl),
                Row(
                  children: [
                    Expanded(
                      child: AppKit.metricCard(
                        context,
                        label: s.mTotalMissions,
                        value: '${progress.totalMissionsCompleted}',
                        icon: Icons.gps_fixed,
                      ),
                    ),
                    const SizedBox(width: AppKit.md),
                    Expanded(
                      child: AppKit.metricCard(
                        context,
                        label: s.mLongestStreak,
                        value: s.days(progress.longestStreak),
                        icon: Icons.local_fire_department_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppKit.md),
                Row(
                  children: [
                    Expanded(
                      child: AppKit.metricCard(
                        context,
                        label: s.mTotalRerolls,
                        value: '${progress.totalRerollsAllTime}',
                        icon: Icons.casino_outlined,
                      ),
                    ),
                    const SizedBox(width: AppKit.md),
                    Expanded(
                      child: AppKit.metricCard(
                        context,
                        label: s.mChaos,
                        value: '${progress.chaosMissionsCompleted}',
                        icon: Icons.warning_amber_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppKit.md),
                // Null means nothing has been tracked yet, which is different
                // from a real 0 percent, so it renders as a dash.
                Row(
                  children: [
                    Expanded(
                      child: FollowThroughRing(
                        rate: rate,
                        label: s.mFollowThrough,
                      ),
                    ),
                    const SizedBox(width: AppKit.md),
                    Expanded(
                      child: AppKit.metricCard(
                        context,
                        label: s.mFollowThroughDesc,
                        value: '$tracked',
                        icon: Icons.receipt_long_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppKit.md),
                Row(
                  children: [
                    Expanded(
                      child: AppKit.metricCard(
                        context,
                        label: s.mAvgXp,
                        value: avgXp.toStringAsFixed(1),
                        icon: Icons.bolt,
                      ),
                    ),
                    const SizedBox(width: AppKit.md),
                    Expanded(
                      child: AppKit.metricCard(
                        context,
                        label: s.mBestDay,
                        value: bestDay == null ? '-' : s.weekdayName(bestDay),
                        icon: Icons.calendar_month_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppKit.xxl),
                AppKit.sectionHeader(context, s, title: s.weekTitle),
                const SizedBox(height: AppKit.md),
                RepaintBoundary(child: WeeklyChart(counts: weekCounts)),
                const SizedBox(height: AppKit.xxl),
                AppKit.sectionHeader(context, s, title: s.monthTitle),
                const SizedBox(height: AppKit.md),
                RepaintBoundary(child: MonthlyChart(counts: monthCounts)),
                const SizedBox(height: AppKit.xxl),
                AppKit.sectionHeader(context, s, title: s.streakCalendarTitle),
                const SizedBox(height: AppKit.md),
                _StreakCalendar(activeDays: activeDays),
                const SizedBox(height: AppKit.xxl),
                AppKit.sectionHeader(context, s, title: s.heatmapTitle),
                const SizedBox(height: AppKit.md),
                RepaintBoundary(child: ActivityHeatmap(counts: heatCounts)),
                const SizedBox(height: AppKit.xxl),
                AppKit.sectionHeader(context, s, title: s.historyCalendarTitle),
                const SizedBox(height: AppKit.md),
                StreakCalendarMonth(
                  counts: HistoryCalendar.countsFor(
                    history,
                    DateTime.now(),
                    code: s.code,
                  ),
                  month: DateTime.now(),
                ),
                const SizedBox(height: AppKit.xl),
                AppDisclosure(
                  title: s.moreStats,
                  icon: Icons.insights_outlined,
                  children: [
                    const BingoCardWidget(),
                    const SizedBox(height: AppKit.lg),
                    const CategoryMasteryCard(),
                    const SizedBox(height: AppKit.lg),
                    CategoryRadar(counts: categoryCounts),
                    const SizedBox(height: AppKit.md),
                    const PersonalBestsCard(),
                    const SizedBox(height: AppKit.md),
                    const MoodInsightCard(),
                    const SizedBox(height: AppKit.md),
                    const WrappedCard(),
                  ],
                ),
                const SizedBox(height: AppKit.xxl),
                AppKit.sectionHeader(context, s, title: s.xpPerCategoryTitle),
                const SizedBox(height: AppKit.md),
                if (progress.totalMissionsCompleted == 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppKit.xl),
                    child: Center(
                      child: Text(
                        s.statsEmpty,
                        style: TextStyle(color: pal.textSecondary),
                      ),
                    ),
                  )
                else
                  ...sortedCategories.map((cat) {
                    final count = categoryCounts[cat.name] ?? 0;
                    final ratio = maxCount == 0 ? 0.0 : count / maxCount;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppKit.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                cat.labelFor(s.code),
                                style: TextStyle(
                                  color: pal.textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '$count',
                                style: TextStyle(
                                  color: pal.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppKit.sm),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppKit.rSm),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: AppKit.md,
                              backgroundColor: pal.emptyBar,
                              valueColor: AlwaysStoppedAnimation(pal.accent),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A 5-week (35-day) calendar grid showing active days.
class _StreakCalendar extends StatelessWidget {
  final Set<DateTime> activeDays;
  const _StreakCalendar({required this.activeDays});

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Build the 35-day grid starting 34 days ago.
    final days = <DateTime>[];
    for (var i = 34; i >= 0; i--) {
      days.add(today.subtract(Duration(days: i)));
    }
    // Weekday labels (Mon-Sun).
    const weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.lg),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekdayLabels
                .map(
                  (l) => Text(
                    l,
                    style: TextStyle(color: pal.textSecondary, fontSize: 10),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppKit.sm),
          for (var week = 0; week < 5; week++)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var day = 0; day < 7; day++)
                  _CalendarCell(
                    day: days[week * 7 + day],
                    isActive: activeDays.contains(days[week * 7 + day]),
                    isToday: days[week * 7 + day] == today,
                    pal: pal,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CalendarCell extends StatelessWidget {
  final DateTime day;
  final bool isActive;
  final bool isToday;
  final AppPalette pal;

  const _CalendarCell({
    required this.day,
    required this.isActive,
    required this.isToday,
    required this.pal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isActive
            ? pal.accent.withValues(alpha: 0.25)
            : pal.emptyBar.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: isToday ? Border.all(color: pal.accent, width: 1.5) : null,
      ),
      child: Center(
        child: Text(
          '${day.day}',
          style: TextStyle(
            color: isActive ? pal.accentText : pal.textSecondary,
            fontSize: 11,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
