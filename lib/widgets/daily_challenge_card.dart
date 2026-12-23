import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/daily_challenge.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/feedback.dart';
import '../widgets/kit.dart';

class DailyChallengeCard extends StatelessWidget {
  const DailyChallengeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final challenge = context.select<BoredomProvider, DailyChallenge?>(
      (p) => p.currentDailyChallenge,
    );
    if (challenge == null) return const SizedBox.shrink();

    final completed = context.select<BoredomProvider, bool>(
      (p) => p.dailyChallengeCompleted,
    );
    final code = s.code;

    return AppKit.card(
      color: completed ? pal.success.withValues(alpha: 0.1) : pal.surface,
      border: Border.all(
        color: completed ? pal.success.withValues(alpha: 0.4) : pal.hairline,
      ),
      padding: const EdgeInsets.all(AppKit.lg),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: completed
                  ? pal.success.withValues(alpha: 0.16)
                  : pal.surfaceElevated,
              borderRadius: BorderRadius.circular(AppKit.rSm),
            ),
            child: Text(challenge.emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: AppKit.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.todayChallenge, style: AppKit.microLabel(context)),
                const SizedBox(height: 2),
                Text(
                  localizedTitle(
                    en: challenge.title,
                    id: challenge.titleId,
                    code: code,
                  ),
                  style: AppKit.displayStyle(
                    context,
                    size: AppKit.fsSubtitle,
                    weight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  localizedTitle(
                    en: challenge.description,
                    id: challenge.descriptionId,
                    code: code,
                  ),
                  style: TextStyle(
                    color: pal.textSecondary,
                    fontSize: AppKit.fsCaption,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppKit.sm),
          completed
              ? Icon(Icons.check_circle, color: pal.success)
              : ElevatedButton(
                  onPressed: () async {
                    buzzIfEnabled(context);
                    final outcome = await showModalBottomSheet<MissionOutcome>(
                      context: context,
                      isScrollControlled: true,
                      builder: (sheetContext) => AppKit.sheetShell(
                        sheetContext,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppKit.lg,
                            AppKit.md,
                            AppKit.lg,
                            AppKit.lg,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s.outcomeQuestion,
                                style: AppKit.displayStyle(
                                  context,
                                  size: AppKit.fsTitle,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: AppKit.lg),
                              _OutcomeOption(
                                label: s.outcomeDone,
                                emoji: '✅',
                                onTap: () => Navigator.of(
                                  sheetContext,
                                ).pop(MissionOutcome.done),
                              ),
                              _OutcomeOption(
                                label: s.outcomePartial,
                                emoji: '🟡',
                                onTap: () => Navigator.of(
                                  sheetContext,
                                ).pop(MissionOutcome.partial),
                              ),
                              _OutcomeOption(
                                label: s.outcomeSkipped,
                                emoji: '⭕️',
                                onTap: () => Navigator.of(
                                  sheetContext,
                                ).pop(MissionOutcome.skipped),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                    // Dismissed without answering: record nothing rather than
                    // assuming a success.
                    if (outcome == null || !context.mounted) return;
                    final provider = context.read<BoredomProvider>();
                    await provider.completeDailyChallenge(outcome);
                    if (!context.mounted) return;
                    final gained = provider.lastXpGained ?? 0;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          gained > 0 ? s.challengeDone(gained) : s.skippedSnack,
                        ),
                        backgroundColor: gained > 0
                            ? pal.success
                            : pal.textSecondary,
                        action: provider.canUndo
                            ? SnackBarAction(
                                label: s.undoAction,
                                textColor: Colors.white,
                                onPressed: () async {
                                  final ok = await provider.undoLastAction();
                                  if (context.mounted && ok) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(s.undoDone)),
                                    );
                                  }
                                },
                              )
                            : null,
                      ),
                    );
                    provider.clearLastXpGained();
                    provider.clearLastUnlockedAchievements();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: Text('+${challenge.rewardXp}'),
                ),
        ],
      ),
    );
  }
}

/// One tappable outcome row in the daily-challenge bottom sheet.
class _OutcomeOption extends StatelessWidget {
  final String label;
  final String emoji;
  final VoidCallback onTap;
  const _OutcomeOption({
    required this.label,
    required this.emoji,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppKit.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppKit.rMd),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppKit.lg,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: BorderRadius.circular(AppKit.rMd),
            border: Border.all(color: pal.hairline),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: AppKit.md),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: pal.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: AppKit.fsBody,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: pal.textSecondary.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
