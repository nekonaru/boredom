import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/app_navigator.dart';
import '../services/bingo.dart';
import '../services/internal_router.dart';
import '../services/category_mastery.dart';
import '../services/weekly_challenge.dart';
import '../widgets/kit.dart';

/// Small home card for the rotating weekly challenge. Rolling it simply
/// starts a mission from the challenge category through the normal guards.
class WeeklyChallengeCard extends StatelessWidget {
  const WeeklyChallengeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final challenge = WeeklyChallenge.forDate(DateTime.now());
    final actions = context.read<BoredomProvider>();
    return AppKit.card(
      color: pal.accent.withValues(alpha: 0.08),
      border: Border.all(color: pal.accent.withValues(alpha: 0.22)),
      padding: const EdgeInsets.all(AppKit.lg),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pal.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppKit.rSm),
            ),
            child: Text(challenge.emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: AppKit.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.weeklyChallengeTitle, style: AppKit.microLabel(context)),
                const SizedBox(height: AppKit.xs),
                Text(
                  localizedTitle(
                    en: challenge.title,
                    id: challenge.titleId,
                    code: s.code,
                  ),
                  style: AppKit.displayStyle(
                    context,
                    size: AppKit.fsSubtitle,
                    weight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppKit.sm),
          FilledButton(
            onPressed: () async {
              final ok = await actions.rollFromCategory(challenge.category);
              if (ok && context.mounted) {
                // Sheet is opened by Home through the same provider state.
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(s.insightRollAction)));
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: pal.accent,
              foregroundColor: pal.onAccent,
              minimumSize: const Size(64, 40),
              padding: const EdgeInsets.symmetric(horizontal: AppKit.md),
            ),
            child: Text('+${challenge.rewardXp}'),
          ),
        ],
      ),
    );
  }
}

/// Shows the pending or paid first-mission bonus of the day.
class RitualCard extends StatelessWidget {
  const RitualCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final progress = context.select<BoredomProvider, UserProgress>(
      (p) => p.progress,
    );
    final done = _today(progress.lastCompletedDate);
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.md),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle : Icons.auto_awesome,
            color: done ? pal.success : pal.accent,
            size: 20,
          ),
          const SizedBox(width: AppKit.sm),
          Expanded(
            child: Text(
              s.ritualDesc,
              style: TextStyle(color: pal.textSecondary, fontSize: 12),
            ),
          ),
          Text(
            '+$s.ritualBonusValue',
            style: TextStyle(
              color: done ? pal.success : pal.accentText,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  static bool _today(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}

/// Weekly bingo card derived from completed categories.
class BingoCardWidget extends StatelessWidget {
  const BingoCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final card = context.select<BoredomProvider, BingoCard>((p) => p.bingoCard);
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.bingoTitle,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: AppKit.fsTitle,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppKit.xs),
          Text(
            s.bingoDesc,
            style: TextStyle(color: pal.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: AppKit.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: AppKit.sm,
              crossAxisSpacing: AppKit.sm,
              childAspectRatio: 2.2,
            ),
            itemCount: card.cells.length,
            itemBuilder: (context, index) {
              final cell = card.cells[index];
              return Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.all(AppKit.xs),
                decoration: BoxDecoration(
                  color: cell.marked
                      ? pal.accent.withValues(alpha: 0.2)
                      : pal.emptyBar,
                  borderRadius: BorderRadius.circular(AppKit.rSm),
                  border: Border.all(
                    color: cell.marked ? pal.accent : Colors.transparent,
                  ),
                ),
                child: Text(
                  cell.category,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: cell.marked ? pal.accentText : pal.textSecondary,
                    fontSize: AppKit.fsCaption,
                    fontWeight: cell.marked
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppKit.sm),
          Text(
            '${card.completedLines}/8',
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsCaption,
            ),
          ),
          const SizedBox(height: AppKit.xs),
          // Days remaining in the current week, Monday start, today included.
          Text(
            s.bingoDaysLeft(8 - DateTime.now().weekday),
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsCaption,
            ),
          ),
          if (card.completedLines < 8)
            Padding(
              padding: const EdgeInsets.only(top: AppKit.xs),
              child: Text(
                s.bingoNextLine(card.completedLines, 8),
                style: TextStyle(
                  color: pal.textSecondary,
                  fontSize: AppKit.fsCaption,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Category mastery overview. Pure derivation from categoryCounts.
class CategoryMasteryCard extends StatelessWidget {
  const CategoryMasteryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final counts = context.select<BoredomProvider, Map<String, int>>(
      (p) => p.progress.categoryCounts,
    );
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.take(4).toList();
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.categoryMasteryTitle,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: AppKit.fsSubtitle,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppKit.md),
          for (final entry in top) _buildMasteryRow(context, entry),
        ],
      ),
    );
  }

  /// One tappable mastery row with level progress toward the next target.
  Widget _buildMasteryRow(BuildContext context, MapEntry<String, int> entry) {
    final s = context.str;
    final pal = context.palette;
    final level = CategoryMastery.levelFor(entry.value);
    final next = CategoryMastery.nextTarget(level);
    final progress = next == null
        ? 1.0
        : (entry.value / next).clamp(0.0, 1.0).toDouble();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppKit.sm),
      child: Semantics(
        label: '${s.masteryViewHistory}: ${entry.key}',
        button: true,
        child: InkWell(
          onTap: () => AppNavigator.goRoute(
            AppRoute.missions,
            argument: _slug(entry.key),
          ),
          borderRadius: BorderRadius.circular(AppKit.rSm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: TextStyle(color: pal.textSecondary, fontSize: 12),
                    ),
                  ),
                  Text(
                    'Lv.$level · ${s.masteryTitle(level)}',
                    style: TextStyle(
                      color: pal.accentText,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppKit.xs),
              LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: pal.emptyBar,
                color: pal.accent,
              ),
              if (next != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppKit.xs),
                  child: Text(
                    s.masteryNextLevel(next),
                    style: TextStyle(color: pal.textSecondary, fontSize: 10),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lowercase ASCII slug: spaces become hyphens, other symbols are dropped.
  static String _slug(String label) {
    final buffer = StringBuffer();
    for (final unit in label.toLowerCase().codeUnits) {
      final isLetter = unit >= 97 && unit <= 122;
      final isDigit = unit >= 48 && unit <= 57;
      if (isLetter || isDigit) {
        buffer.writeCharCode(unit);
      } else if ((unit == 32 || unit == 45) && buffer.isNotEmpty) {
        // Space becomes a hyphen; an existing hyphen is kept. Skip repeats.
        if (!buffer.toString().endsWith('-')) buffer.write('-');
      }
    }
    var slug = buffer.toString();
    while (slug.endsWith('-')) {
      slug = slug.substring(0, slug.length - 1);
    }
    return slug;
  }
}
