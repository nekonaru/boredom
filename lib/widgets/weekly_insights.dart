import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/insights.dart';
import '../widgets/kit.dart';
import '../widgets/mission_sheet.dart';

/// Behavioural observations derived from the completion history.
///
/// Renders nothing at all when there is not enough history to justify a
/// claim, rather than padding with placeholders.
class WeeklyInsights extends StatelessWidget {
  const WeeklyInsights({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final code = s.code;
    final history = context.select<BoredomProvider, List<CompletedMission>>(
      (p) => p.history,
    );
    // `history` only changes on a completion, so this widget rebuilds then.
    // Day rollover is handled by HomeScreen's refreshIfDayChanged() which
    // notifies the provider; the next build picks up the new date.

    if (history.length < 5) return const SizedBox.shrink();
    final items = Insights.build(history, DateTime.now());
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.insightsTitle,
          style: TextStyle(
            color: pal.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((i) => _InsightTile(insight: i, code: code, s: s)),
        // The gap lives in here, not in the caller. Sibling SizedBoxes in
        // Home left ~56pt of dead space for exactly the new players this
        // widget hides itself from.
        const SizedBox(height: 28),
      ],
    );
  }
}

class _InsightTile extends StatelessWidget {
  final Insight insight;
  final String code;
  final AppStrings s;
  const _InsightTile({
    required this.insight,
    required this.code,
    required this.s,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Text(insight.emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    insight.title(code),
                    style: TextStyle(
                      color: pal.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    insight.detail(code),
                    style: TextStyle(
                      color: pal.textSecondary,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                  if (insight.categoryName != null) ...[
                    const SizedBox(height: AppKit.sm),
                    TextButton(
                      onPressed: () async {
                        final provider = context.read<BoredomProvider>();
                        final ok = await provider
                            .rollFromCategory(insight.categoryName!);
                        if (ok && context.mounted) {
                          await showMissionSheet(context);
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: pal.accentText,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(44, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(s.insightRollAction),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
