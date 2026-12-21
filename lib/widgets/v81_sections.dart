import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/boredom_rank.dart';
import '../models/journal_entry.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/daily_prompt_catalog.dart';
import '../services/memory_service.dart';
import '../services/share_card.dart';
import '../utils/date_format.dart';
import 'kit.dart';

/// Resurfaces completions from the same day a week, a month or a year ago.
class OnThisDayCard extends StatelessWidget {
  const OnThisDayCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final history = context.select<BoredomProvider, List<CompletedMission>>(
      (p) => p.history,
    );
    final hits = MemoryService.onThisDay(history, DateTime.now());
    if (hits.isEmpty) return const SizedBox.shrink();
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.onThisDayTitle,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: AppKit.fsSubtitle,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppKit.sm),
          for (final hit in hits)
            Padding(
              padding: const EdgeInsets.only(bottom: AppKit.xs),
              child: Row(
                children: [
                  Text(
                    hit.entries.first.emoji,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: AppKit.sm),
                  Expanded(
                    child: Text(
                      hit.entries.map((e) => e.title).join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: pal.textPrimary,
                        fontSize: AppKit.fsBody,
                      ),
                    ),
                  ),
                  Text(
                    s.memoryAgo(hit.daysAgo),
                    style: TextStyle(
                      color: pal.textSecondary,
                      fontSize: AppKit.fsCaption,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One reflection question per day, saved through the existing journal.
/// The mission id is a stable date key so a day keeps exactly one answer.
class DailyPromptCard extends StatefulWidget {
  const DailyPromptCard({super.key});

  @override
  State<DailyPromptCard> createState() => _DailyPromptCardState();
}

class _DailyPromptCardState extends State<DailyPromptCard> {
  final _controller = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final now = DateTime.now();
    final prompt = DailyPromptCatalog.forDate(now);
    final key =
        'prompt:${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final journal = context.select<BoredomProvider, List<JournalEntry>>(
      (p) => p.journal,
    );
    final existing = journal.where((e) => e.missionId == key).firstOrNull;
    if (!_loaded) {
      _loaded = true;
      _controller.text = existing?.note ?? '';
    }
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.dailyPromptTitle,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsCaption,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: AppKit.xs),
          Text(
            localizedTitle(en: prompt.text, id: prompt.textId, code: s.code),
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: AppKit.fsBody,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppKit.sm),
          TextField(
            controller: _controller,
            maxLines: 2,
            maxLength: 200,
            decoration: const InputDecoration(
              isDense: true,
              border: OutlineInputBorder(),
              counterText: '',
            ),
          ),
          const SizedBox(height: AppKit.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () async {
                final text = _controller.text.trim();
                if (text.isEmpty) return;
                await context.read<BoredomProvider>().writeJournal(
                  key,
                  text,
                  JournalMood.okay,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(s.dialogSave)));
                }
              },
              child: Text(s.dialogSave),
            ),
          ),
        ],
      ),
    );
  }
}

/// Longest streak, busiest day and favourite hour, all derived.
class PersonalBestsCard extends StatelessWidget {
  const PersonalBestsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final progress = context.select<BoredomProvider, UserProgress>(
      (p) => p.progress,
    );
    final history = context.select<BoredomProvider, List<CompletedMission>>(
      (p) => p.history,
    );
    final busiest = MemoryService.busiestDay(history);
    final hour = MemoryService.bestHour(history);
    Widget row(String emoji, String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: AppKit.xs),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: AppKit.sm),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: pal.textSecondary,
                fontSize: AppKit.fsBody,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: AppKit.fsBody,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.personalBestsTitle,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: AppKit.fsSubtitle,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppKit.sm),
          row('🔥', s.bestLongestStreak, '${progress.longestStreak}'),
          if (busiest != null)
            row(
              '📅',
              s.bestBusiestDay,
              formatHistoryDate(busiest, code: s.code),
            ),
          if (hour != null)
            row('🕐', s.bestHour, '${hour.toString().padLeft(2, '0')}:00'),
        ],
      ),
    );
  }
}

/// Category that most often leaves you in a great mood, from the journal.
class MoodInsightCard extends StatelessWidget {
  const MoodInsightCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final history = context.select<BoredomProvider, List<CompletedMission>>(
      (p) => p.history,
    );
    final journal = context.select<BoredomProvider, List<JournalEntry>>(
      (p) => p.journal,
    );
    final best = MemoryService.bestCategory(history, journal);
    if (best == null) return const SizedBox.shrink();
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.lg),
      child: Row(
        children: [
          Icon(Icons.favorite, size: 22, color: pal.warning),
          const SizedBox(width: AppKit.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.moodInsightTitle,
                  style: TextStyle(
                    color: pal.textPrimary,
                    fontSize: AppKit.fsBody,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  s.moodInsightDesc(best),
                  style: TextStyle(
                    color: pal.textSecondary,
                    fontSize: AppKit.fsCaption,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A short shareable year view. Opens as a sheet so Stats stays calm.
class WrappedCard extends StatelessWidget {
  const WrappedCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.lg),
      child: Row(
        children: [
          Icon(Icons.redeem, size: 24, color: pal.accentText),
          const SizedBox(width: AppKit.md),
          Expanded(
            child: Text(
              s.wrappedTitle,
              style: TextStyle(
                color: pal.textPrimary,
                fontSize: AppKit.fsBody,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () => showWrappedSheet(context),
            child: Text(s.wrappedOpen),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet with the year numbers and one share action.
Future<void> showWrappedSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _WrappedSheet(),
  );
}

class _WrappedSheet extends StatelessWidget {
  const _WrappedSheet();

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final provider = context.read<BoredomProvider>();
    final history = provider.history;
    final real = history
        .where((e) => e.outcome != MissionOutcome.skipped)
        .length;
    final counts = <String, int>{};
    for (final e in history) {
      if (e.outcome == MissionOutcome.skipped) continue;
      counts[e.categoryLabel] = (counts[e.categoryLabel] ?? 0) + 1;
    }
    final top = counts.isEmpty
        ? '-'
        : counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    final rank = BoredomRanks.title(provider.progress.totalXp, code: s.code);
    return AppKit.sheetShell(
      context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppKit.lg,
          AppKit.md,
          AppKit.lg,
          AppKit.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.wrappedTitle,
              style: TextStyle(
                color: pal.textPrimary,
                fontSize: AppKit.fsSubtitle,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppKit.md),
            if (real == 0)
              Text(s.wrappedNoData, style: TextStyle(color: pal.textSecondary))
            else ...[
              Text(
                s.wrappedRealThings(real),
                style: TextStyle(
                  color: pal.accentText,
                  fontSize: AppKit.fsTitle,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: AppKit.sm),
              Text(
                '${s.wrappedTopCategory}: $top',
                style: TextStyle(
                  color: pal.textPrimary,
                  fontSize: AppKit.fsBody,
                ),
              ),
              const SizedBox(height: AppKit.xs),
              Text(
                '${s.rankTitle}: $rank',
                style: TextStyle(
                  color: pal.textPrimary,
                  fontSize: AppKit.fsBody,
                ),
              ),
              const SizedBox(height: AppKit.lg),
              SizedBox(
                width: double.infinity,
                child: AppKit.outlineButton(
                  context: context,
                  label: s.wrappedShare,
                  onPressed: () =>
                      ShareCard.shareText(s.wrappedText(real, top, rank)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
