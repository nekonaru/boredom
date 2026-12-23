import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/mission.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/preference_memory.dart';
import '../services/share_card.dart';
import '../utils/feedback.dart';
import '../widgets/kit.dart';
import '../widgets/mission_steps.dart';
import 'accessible.dart';
import 'focus_session.dart';

/// Shows the mission card as a bottom sheet that cannot be casually
/// dismissed (so the user thinks ACCEPT vs REROLL instead of swiping away).
Future<void> showMissionSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => const MissionSheet(),
  );
}

class MissionSheet extends StatefulWidget {
  const MissionSheet({super.key});

  @override
  State<MissionSheet> createState() => _MissionSheetState();
}

class _MissionSheetState extends State<MissionSheet> {
  // UI-level guard: once ACCEPT is tapped, every button disables until the
  // flow finishes or the sheet closes. Second layer above the guard already
  // in BoredomProvider.completeMission: the provider is safe from double XP
  // even without this, but this stops spam taps from visibly flickering.
  bool _isSubmitting = false;

  /// Single entry point for all three outcome buttons, so the submitting
  /// guard and the close behave identically no matter which was tapped.
  Future<void> _submit(
    BuildContext context,
    BoredomProvider provider,
    MissionOutcome outcome,
  ) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    haptic(context, HapticKind.accept);
    await provider.completeMission(outcome);
    // The sheet closes itself: once currentMission becomes null, build()
    // renders nothing and the post-frame callback pops this route.
  }

  /// Shared by the reroll button and the swipe gesture so both behave the
  /// same, including the out-of-budget message.
  Future<void> _reroll(
    BuildContext context,
    BoredomProvider provider,
    AppStrings s,
  ) async {
    buzzIfEnabled(context);
    final ok = await provider.rerollMission();
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.rerollEmpty)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final instance = context.select<BoredomProvider, MissionInstance?>(
      (p) => p.currentMission,
    );

    if (instance == null) {
      // Mission was finished or dismissed from outside, close the sheet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Navigator.of(context).canPop()) Navigator.of(context).pop();
      });
      return const SizedBox.shrink();
    }

    final provider = context.read<BoredomProvider>();
    final mission = instance.mission;
    final code = s.code;
    final title = localizedTitle(
      en: mission.title,
      id: mission.titleId,
      code: code,
    );
    final description = localizedTitle(
      en: mission.description,
      id: mission.descriptionId,
      code: code,
    );
    final isFav = context.select<BoredomProvider, bool>(
      (p) => p.isFavorite(mission.id),
    );
    final isDisliked = context.select<BoredomProvider, bool>(
      (p) => p.isDisliked(mission.id),
    );
    final isSaved = context.select<BoredomProvider, bool>(
      (p) => p.isSavedForLater(mission.id),
    );
    final categoryMuted = context.select<BoredomProvider, bool>(
      (p) => p.isCategoryMuted(mission.category.name),
    );
    final rerollsLeft = context.select<BoredomProvider, int>(
      (p) => p.rerollsLeft,
    );
    // Subscribe so the finish button relabels and recolors the moment the
    // last step is ticked (reading it inline would leave it stale).
    final allStepsComplete = context.select<BoredomProvider, bool>(
      (p) => p.allStepsComplete,
    );

    final projectedXp = BoredomProvider.xpForDate(
      mission.baseXp,
      DateTime.now(),
    );
    // One honest line from the record, never a guess from two data points.
    final memory = PreferenceMemory.summarize(provider.history);
    final memoryLine = memory == null
        ? null
        : (memory.topCategory != null
              ? s.memoryCategory(memory.topCategory!)
              : s.memoryFinished(memory.finished));

    return GestureDetector(
      // Swipe right accepts, swipe left rerolls. The buttons stay, so this
      // is an accelerator, never the only way to act.
      onHorizontalDragEnd: (details) {
        if (_isSubmitting) return;
        final velocity = details.primaryVelocity ?? 0;
        if (velocity > 300) {
          _submit(context, provider, MissionOutcome.done);
        } else if (velocity < -300) {
          _reroll(context, provider, s);
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.92,
          ),
          // Shared sheet shell: same grabber, radius and SafeArea as every
          // other modal in the app.
          child: AppKit.sheetShell(
            context,
            // Scrollable so long titles, big text scales, and short viewports
            // do not overflow.
            child: TweenAnimationBuilder<double>(
              // The reveal: the card settles in instead of snapping.
              tween: Tween(begin: 0, end: 1),
              duration: AppKit.motion(
                context,
                const Duration(milliseconds: 280),
              ),
              curve: AppKit.easeOut,
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.scale(
                  scale: 0.97 + 0.03 * value,
                  child: child,
                ),
              ),
              child: SingleChildScrollView(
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
                    // Header: number + side actions (favorite / dislike / save /
                    // share). Actions sit in their own row so the title stays
                    // readable on small screens.
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.missionNo(instance.missionNumber),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppKit.microLabel(context),
                          ),
                        ),
                        _ActionIcon(
                          icon: isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? pal.danger : pal.textSecondary,
                          tooltip: s.favoritesTitle,
                          onPressed: () => provider.toggleFavorite(mission.id),
                        ),
                        const SizedBox(width: AppKit.sm),
                        _ActionIcon(
                          icon: isDisliked
                              ? Icons.thumb_down
                              : Icons.thumb_down_outlined,
                          color: isDisliked ? pal.warning : pal.textSecondary,
                          tooltip: s.notInterested,
                          onPressed: () => provider.toggleDislike(mission.id),
                        ),
                        const SizedBox(width: AppKit.sm),
                        _ActionIcon(
                          icon: isSaved
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: isSaved ? pal.success : pal.textSecondary,
                          tooltip: s.savedForLater,
                          onPressed: () async {
                            await provider.saveForLater(mission.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(s.savedForLater)),
                              );
                            }
                          },
                        ),
                        const SizedBox(width: AppKit.sm),
                        _ActionIcon(
                          icon: Icons.ios_share,
                          color: pal.textSecondary,
                          tooltip: s.shareCard,
                          onPressed: () async {
                            final box =
                                context.findRenderObject() as RenderBox?;
                            final origin = box == null
                                ? null
                                : box.localToGlobal(Offset.zero) & box.size;
                            // The sheet is shown before the mission is accepted, so
                            // this is the XP the mission is worth *now*: on a
                            // weekend the base value would understate it by half.
                            final ok = await ShareCard.shareMission(
                              emoji: mission.emoji,
                              title: title,
                              description: description,
                              xp: projectedXp,
                              level: provider.progress.level,
                              levelTitle: provider.progress.levelTitleFor(
                                s.code,
                              ),
                              accent: pal.accent,
                              palette: pal,
                              background: pal.background,
                              code: s.code,
                              origin: origin,
                            );
                            if (!ok && context.mounted) {
                              // Fall back to plain text so a share is never a
                              // silent no-op.
                              await ShareCard.shareText(
                                s.shareText(
                                  title,
                                  projectedXp,
                                  provider.progress.level,
                                ),
                                origin: origin,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(s.shareCardFailed)),
                                );
                              }
                            }
                          },
                        ),
                        const SizedBox(width: AppKit.sm),
                        _ActionIcon(
                          icon: Icons.timer_outlined,
                          color: pal.textSecondary,
                          tooltip: s.focusTitle,
                          onPressed: () => showFocusSession(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppKit.xl),
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppKit.rHero),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              pal.accent.withValues(alpha: 0.26),
                              pal.surfaceElevated,
                            ],
                          ),
                          border: Border.all(
                            color: pal.accent.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          mission.emoji,
                          style: const TextStyle(fontSize: 44),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppKit.md),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppKit.displayStyle(
                        context,
                        size: AppKit.fsHeadline,
                        height: 1.1,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: AppKit.md),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: pal.textSecondary,
                        fontSize: AppKit.fsSubtitle,
                        height: 1.5,
                      ),
                    ),
                    if (memoryLine != null) ...[
                      const SizedBox(height: AppKit.sm),
                      Center(
                        child: Text(
                          memoryLine,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: pal.accentText,
                            fontSize: AppKit.fsCaption,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppKit.xl),
                    MissionSteps(provider: provider, s: s, pal: pal),
                    const SizedBox(height: AppKit.xl),
                    Wrap(
                      spacing: AppKit.md,
                      runSpacing: AppKit.md,
                      children: [
                        _InfoPill(label: mission.category.labelFor(code)),
                        if (provider.moodBeforeRoll != null)
                          _InfoPill(
                            label: s.moodLabel(
                              Mood.values.firstWhere(
                                (m) => m.name == provider.moodBeforeRoll,
                                orElse: () => Mood.normal,
                              ),
                            ),
                          ),
                        _InfoPill(label: mission.difficultyStars),
                        _InfoPill(
                          label: s.minutesShort(mission.maxTime.minutes),
                        ),
                        _InfoPill(
                          label: '+${mission.baseXp} XP',
                          highlight: true,
                        ),
                        if (BoredomProvider.isWeekend(DateTime.now()))
                          _InfoPill(label: s.weekendTag, highlight: true),
                        if (categoryMuted) _InfoPill(label: s.mutedLabel),
                      ],
                    ),
                    const SizedBox(height: AppKit.lg),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () async {
                          final changed = await provider.toggleCategoryMuted(
                            mission.category,
                          );
                          if (!changed && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(s.muteLastBlocked)),
                            );
                          }
                        },
                        icon: const Icon(
                          Icons.visibility_off_outlined,
                          size: 16,
                        ),
                        label: Text(
                          categoryMuted ? s.unmuted : s.notInterested,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: pal.textSecondary,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppKit.xxl),
                    // Action row: reroll on the left, done (primary) on the right.
                    Row(
                      children: [
                        Expanded(
                          child: AppKit.outlineButton(
                            context: context,
                            label: s.rerollBtn(rerollsLeft),
                            loading: _isSubmitting,
                            onPressed: _isSubmitting
                                ? null
                                : () => _reroll(context, provider, s),
                          ),
                        ),
                        const SizedBox(width: AppKit.md),
                        Expanded(
                          flex: 2,
                          child: AppKit.primaryButton(
                            context: context,
                            label: _isSubmitting
                                ? ''
                                : (allStepsComplete
                                      ? s.finishBtn
                                      : s.acceptBtn),
                            loading: _isSubmitting,
                            backgroundColor: allStepsComplete
                                ? pal.success
                                : null,
                            onPressed: _isSubmitting
                                ? null
                                : () => _submit(
                                    context,
                                    provider,
                                    MissionOutcome.done,
                                  ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppKit.md),
                    // Optional difficulty rating: it rides along with the
                    // next completion and teaches the generator which
                    // missions are too hard, without a required step.
                    Text(
                      s.difficultyFeedbackTitle,
                      style: TextStyle(
                        color: pal.textSecondary,
                        fontSize: AppKit.fsCaption,
                      ),
                    ),
                    const SizedBox(height: AppKit.xs),
                    Wrap(
                      spacing: AppKit.sm,
                      children: [
                        for (final option in [
                          (DifficultyFeedback.tooEasy, s.tooEasy),
                          (DifficultyFeedback.justRight, s.justRight),
                          (DifficultyFeedback.tooHard, s.tooHard),
                        ])
                          ChoiceChip(
                            label: Text(option.$2),
                            selected: provider.pendingDifficulty == option.$1,
                            onSelected: (_) => provider.setPendingDifficulty(
                              provider.pendingDifficulty == option.$1
                                  ? null
                                  : option.$1,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppKit.md),
                    // Outcome tracking. One extra row, no extra tap: the primary
                    // button above is still "Done", and these record the honest
                    // answer without a follow-up dialog that could be dismissed
                    // and lose the completion.
                    Row(
                      children: [
                        Expanded(
                          child: AppKit.outlineButton(
                            context: context,
                            label: s.outcomePartial,
                            loading: _isSubmitting,
                            onPressed: _isSubmitting
                                ? null
                                : () => _submit(
                                    context,
                                    provider,
                                    MissionOutcome.partial,
                                  ),
                            foregroundColor: pal.textPrimary,
                          ),
                        ),
                        const SizedBox(width: AppKit.md),
                        Expanded(
                          child: AppKit.outlineButton(
                            context: context,
                            label: s.outcomeSkipped,
                            loading: _isSubmitting,
                            onPressed: _isSubmitting
                                ? null
                                : () => _submit(
                                    context,
                                    provider,
                                    MissionOutcome.skipped,
                                  ),
                            foregroundColor: pal.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppKit.md),
                    Center(
                      child: TextButton(
                        onPressed: _isSubmitting
                            ? null
                            : () {
                                provider.dismissMission();
                                Navigator.of(context).pop();
                              },
                        child: Text(
                          s.skipBtn,
                          style: TextStyle(color: pal.textSecondary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One compact icon action in the mission sheet header.
class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;
  const _ActionIcon({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AccessibleIconButton(
      onPressed: onPressed,
      icon: icon,
      color: color,
      tooltip: tooltip,
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final bool highlight;
  const _InfoPill({required this.label, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return AppKit.card(
      color: highlight ? pal.success.withValues(alpha: 0.18) : pal.emptyBar,
      padding: const EdgeInsets.symmetric(
        horizontal: AppKit.md,
        vertical: AppKit.xs,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: highlight ? pal.success : pal.textSecondary,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
