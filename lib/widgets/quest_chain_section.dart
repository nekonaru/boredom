import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/achievement.dart';
import '../models/quest_chain.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/feedback.dart';
import '../widgets/kit.dart';

class QuestChainSection extends StatelessWidget {
  const QuestChainSection({super.key});

  @override
  Widget build(BuildContext context) {
    final chain = context.select<BoredomProvider, QuestChain?>(
      (p) => p.currentChain,
    );

    if (chain == null) {
      return const _NoActiveChain();
    }

    final s = context.str;
    final pal = context.palette;
    final code = s.code;
    final stepIndex = context.select<BoredomProvider, int>(
      (p) => p.currentChainStepIndex,
    );
    final step = chain.steps[stepIndex];
    final isLastStep = stepIndex == chain.steps.length - 1;

    return Container(
      padding: const EdgeInsets.all(AppKit.lg),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(AppKit.rLg),
        border: Border.all(color: pal.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(chain.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: AppKit.sm),
              Expanded(
                child: Text(
                  localizedTitle(
                    en: chain.title,
                    id: chain.titleId,
                    code: code,
                  ),
                  style: AppKit.displayStyle(
                    context,
                    size: AppKit.fsTitle,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              Text(
                s.stepOf(stepIndex + 1, chain.steps.length),
                style: TextStyle(
                  color: pal.textSecondary,
                  fontSize: AppKit.fsCaption,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.route_outlined,
                size: AppKit.fsTitle,
                color: pal.accentText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppKit.rPill),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: 0,
                      end:
                          (chain.steps.length - stepIndex) / chain.steps.length,
                    ),
                    duration: AppKit.motion(
                      context,
                      const Duration(milliseconds: 450),
                    ),
                    curve: AppKit.easeOut,
                    builder: (context, hp, _) => LinearProgressIndicator(
                      value: hp,
                      minHeight: 8,
                      backgroundColor: pal.emptyBar,
                      valueColor: AlwaysStoppedAnimation(pal.danger),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                s.bossHp(chain.steps.length - stepIndex, chain.steps.length),
                style: TextStyle(
                  color: pal.danger,
                  fontSize: AppKit.fsCaption,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            localizedTitle(en: step.title, id: step.titleId, code: code),
            style: TextStyle(
              color: pal.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            localizedTitle(
              en: step.description,
              id: step.descriptionId,
              code: code,
            ),
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsBody,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _confirmAbandon(context, s),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: pal.danger,
                    side: BorderSide(color: pal.danger),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppKit.rMd),
                    ),
                  ),
                  child: Text(s.chainCancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () async {
                    buzzIfEnabled(context);
                    final provider = context.read<BoredomProvider>();
                    final unlocked = await provider.completeCurrentChainStep();
                    if (!context.mounted) return;
                    final undo = provider.canUndo;
                    if (isLastStep) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            s.chainComplete(
                              localizedTitle(
                                en: chain.title,
                                id: chain.titleId,
                                code: code,
                              ),
                              chain.rewardXp,
                            ),
                          ),
                          backgroundColor: pal.success,
                          action: undo
                              ? SnackBarAction(
                                  label: s.undoAction,
                                  textColor: Colors.white,
                                  onPressed: () async {
                                    final ok = await provider.undoLastAction();
                                    if (context.mounted && ok) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text(s.undoDone)),
                                      );
                                    }
                                  },
                                )
                              : null,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(s.chainStepNext)));
                    }
                    _showAchievementSnackbars(context, s, unlocked);
                  },
                  child: Text(isLastStep ? s.chainFinish : s.chainStepDone),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmAbandon(BuildContext context, AppStrings s) {
    final pal = context.palette;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: pal.surfaceElevated,
        title: Text(s.abandonTitle, style: TextStyle(color: pal.textPrimary)),
        content: Text(
          s.abandonBody,
          style: TextStyle(color: pal.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.abandonKeep),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await context.read<BoredomProvider>().abandonChain();
              if (context.mounted) navigator.pop();
            },
            child: Text(s.abandonConfirm, style: TextStyle(color: pal.danger)),
          ),
        ],
      ),
    );
  }

  void _showAchievementSnackbars(
    BuildContext context,
    AppStrings s,
    List<Achievement> unlocked,
  ) {
    final pal = context.palette;
    for (final a in unlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${s.achievementSnack} ${a.emoji} ${localizedTitle(en: a.title, id: a.titleId, code: s.code)}',
          ),
          backgroundColor: pal.accent,
        ),
      );
    }
  }
}

class _NoActiveChain extends StatelessWidget {
  const _NoActiveChain();

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final code = s.code;
    final chains = context.select<BoredomProvider, List<QuestChain>>(
      (p) => p.availableChains,
    );
    final actions = context.read<BoredomProvider>();

    return AppKit.card(
      color: pal.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppKit.lg,
              AppKit.lg,
              AppKit.lg,
              AppKit.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('🧩', style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: AppKit.sm),
                    Expanded(
                      child: Text(
                        s.chainsTitle,
                        style: AppKit.displayStyle(
                          context,
                          size: AppKit.fsTitle,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppKit.xs),
                Text(
                  s.chainsDesc,
                  style: TextStyle(
                    color: pal.textSecondary,
                    fontSize: AppKit.fsCaption,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          // Rows share the card surface and separate by hairlines, instead of
          // each one being its own card inside a card.
          for (var i = 0; i < chains.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: AppKit.lg,
                endIndent: AppKit.lg,
                color: pal.hairline,
              ),
            InkWell(
              onTap: () => actions.startChain(chains[i].id),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppKit.lg,
                  vertical: AppKit.md,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: pal.surfaceElevated,
                        borderRadius: BorderRadius.circular(AppKit.rSm),
                      ),
                      child: Text(
                        chains[i].emoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    const SizedBox(width: AppKit.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizedTitle(
                              en: chains[i].title,
                              id: chains[i].titleId,
                              code: code,
                            ),
                            style: TextStyle(
                              color: pal.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: AppKit.fsBody,
                            ),
                          ),
                          Text(
                            s.chainStepsReward(
                              chains[i].steps.length,
                              chains[i].rewardXp,
                            ),
                            style: TextStyle(
                              color: pal.textSecondary,
                              fontSize: AppKit.fsCaption,
                            ),
                          ),
                        ],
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
          ],
          const SizedBox(height: AppKit.sm),
        ],
      ),
    );
  }
}
