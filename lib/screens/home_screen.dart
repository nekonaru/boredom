import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/boredom_rank.dart';
import '../models/mission.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/app_navigator.dart';
import '../services/internal_router.dart';
import '../services/memory_service.dart';
import '../services/mission_pack_catalog.dart';
import '../utils/app_theme.dart';
import '../utils/feedback.dart';
import '../widgets/celebration.dart';
import '../widgets/kit.dart';
import '../widgets/selector_row.dart';
import '../widgets/xp_bar.dart';
import '../widgets/mission_sheet.dart';
import '../widgets/quick_find.dart';
import '../widgets/coachmark.dart';
import '../widgets/micro_action_sheet.dart';
import '../widgets/plan_block_card.dart';
import '../widgets/v81_sections.dart';
import '../widgets/would_you_rather.dart';
import '../widgets/accessible.dart';
import '../widgets/daily_challenge_card.dart';
import '../widgets/weekly_summary.dart';
import '../widgets/weekly_insights.dart';
import '../widgets/v53_sections.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _undoTimer;
  DateTime? _undoUntil;
  bool _filtersOpen = false;
  bool _showAdvanced = false;

  /// Only one zone row is open at a time, so the screen never grows into a
  /// wall again.
  String? _openRow;

  /// One compact zone row that expands to the existing widget inline.
  Widget _expandable({
    required BuildContext context,
    required String id,
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    final pal = context.palette;
    final open = _openRow == id;
    return Column(
      children: [
        Semantics(
          expanded: open,
          child: AppKit.row(
            context: context,
            icon: icon,
            title: title,
            subtitle: subtitle,
            onTap: () => setState(() => _openRow = open ? null : id),
            trailing: AnimatedRotation(
              turns: open ? 0.5 : 0,
              duration: AppKit.motion(context, AppKit.motionFast),
              child: Icon(
                Icons.expand_more,
                size: 20,
                color: pal.textSecondary,
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: AppKit.motion(context),
          curve: AppKit.easeOut,
          alignment: Alignment.topCenter,
          child: open
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppKit.lg,
                    0,
                    AppKit.lg,
                    AppKit.lg,
                  ),
                  child: child,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  /// Strips the closing period so the headline can end on an accent-colored
  /// dot instead of a plain one.
  static String _headlineLead(String headline) => headline.endsWith('.')
      ? headline.substring(0, headline.length - 1)
      : headline;

  Future<void> _openMicroAction(
    BuildContext context,
    AppStrings s,
    BoredomProvider actions,
  ) async {
    final done = await showMicroActionSheet(context);
    if (!context.mounted) return;
    if (done == true) _handleCompletion(context, s, actions);
  }

  @override
  @override
  void dispose() {
    _undoTimer?.cancel();
    super.dispose();
  }

  /// Starts the persistent undo chip. It outlives the celebration overlay and
  /// counts down the same window the provider enforces.
  void _startUndoCountdown(BoredomProvider provider) {
    _undoTimer?.cancel();
    setState(() => _undoUntil = DateTime.now().add(provider.undoWindow));
    _undoTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_undoUntil == null || !DateTime.now().isBefore(_undoUntil!)) {
        timer.cancel();
        setState(() => _undoUntil = null);
      } else {
        setState(() {});
      }
    });
  }

  void _clearUndoCountdown() {
    _undoTimer?.cancel();
    // Callers may run after an await, so Home can already be gone.
    if (mounted && _undoUntil != null) setState(() => _undoUntil = null);
  }

  Widget _undoChip(
    BuildContext context,
    AppStrings s,
    BoredomProvider provider,
  ) {
    final pal = context.palette;
    final until = _undoUntil;
    if (until == null || !provider.canUndo) return const SizedBox.shrink();
    final label = AppKit.countdownLabel(until.difference(DateTime.now()));
    return Padding(
      padding: const EdgeInsets.only(top: AppKit.md),
      child: CoachmarkHost(
        id: 'undo',
        message: s.coachmarkUndo,
        enabled: true,
        seen: provider.seenCoachmarks,
        onSeen: (id) => provider.markCoachmarkSeen(id),
        child: Material(
          color: pal.surfaceElevated,
          borderRadius: BorderRadius.circular(AppKit.rPill),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppKit.rPill),
            onTap: () async {
              final ok = await provider.undoLastComplete();
              _clearUndoCountdown();
              if (context.mounted && ok) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(s.undoDone)));
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppKit.md,
                vertical: AppKit.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.undo, size: 16, color: pal.accent),
                  const SizedBox(width: AppKit.xs),
                  // Flexible so a large text scale ellipsizes instead of
                  // overflowing the pill.
                  Flexible(
                    child: Text(
                      '${s.undoAction}  $label',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: pal.textPrimary,
                        fontSize: AppKit.fsCaption,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleCompletion(
    BuildContext context,
    AppStrings s,
    BoredomProvider provider,
  ) {
    // Called from a handler after an await, so it must not subscribe:
    // listen:true outside build asserts in debug builds.
    final pal = context.read<ThemeProvider>().paletteFor(
      MediaQuery.of(context).platformBrightness,
    );
    final code = s.code;
    final gained = provider.lastXpGained;
    final unlocked = provider.lastUnlockedAchievements;
    final leveledUpTo = provider.lastLevelUpTo;

    if (gained == null && unlocked.isEmpty) return;

    Future<void> undo() async {
      final ok = await provider.undoLastComplete();
      _clearUndoCountdown();
      if (context.mounted && ok) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.undoDone)));
      }
    }

    // A persistent chip stays on Home after the celebration fades, with the
    // remaining time from the undo window setting.
    if (provider.canUndo) _startUndoCountdown(provider);

    if (gained != null && gained > 0) {
      // Success moment: confetti plus any achievement just unlocked, with
      // undo offered in place of the old plain snackbar.
      String? subtitle;
      if (unlocked.isNotEmpty) {
        subtitle = unlocked
            .map(
              (a) =>
                  '${a.emoji} ${localizedTitle(en: a.title, id: a.titleId, code: code)}',
            )
            .join('\n');
      }
      if (provider.lastFreezeUsed) {
        subtitle = subtitle == null
            ? s.freezeUsed
            : '$subtitle\n${s.freezeUsed}';
      }
      showCelebration(
        context,
        emoji: '🎉',
        title: s.xpSnack(gained),
        subtitle: subtitle,
        accent: pal.success,
        actionLabel: provider.canUndo ? s.undoAction : null,
        onAction: provider.canUndo ? undo : null,
      );
    } else if (unlocked.isNotEmpty) {
      // No XP (skipped or partial) but an achievement still opened:
      // celebrate the achievement on its own.
      final first = unlocked.first;
      showCelebration(
        context,
        emoji: first.emoji,
        title: localizedTitle(en: first.title, id: first.titleId, code: code),
        subtitle: s.achievementSnack,
        accent: pal.accent,
      );
    } else {
      // Honest neutral feedback for a skipped or partial outcome.
      AppKit.showXp(
        context,
        s,
        gained: gained ?? 0,
        usedFreeze: provider.lastFreezeUsed,
        onUndo: provider.canUndo ? undo : null,
      );
    }

    if (leveledUpTo != null) {
      // A distinct moment from the XP gain: the level title actually
      // changed, so give it its own beat instead of hiding it in a subtitle.
      showCelebration(
        context,
        emoji: '⬆️',
        title: s.levelUpTitle(leveledUpTo),
        subtitle: provider.progress.levelTitleFor(code),
        accent: pal.accent,
        duration: AppKit.motion(context, const Duration(milliseconds: 2000)),
      );
    }

    if (provider.lastBingoLine) {
      showCelebration(
        context,
        emoji: '🎯',
        title: s.bingoTitle,
        subtitle: s.bingoLineDone,
        accent: pal.success,
      );
    }
    provider.clearLastBingoLine();

    provider.clearLastXpGained();
    provider.clearLastUnlockedAchievements();
    provider.clearLastLevelUp();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final progress = context.select<BoredomProvider, UserProgress>(
      (p) => p.progress,
    );
    final selectedMood = context.select<BoredomProvider, Mood>(
      (p) => p.selectedMood,
    );
    final selectedTime = context.select<BoredomProvider, TimeBudget>(
      (p) => p.selectedTime,
    );
    final selectedLocation = context.select<BoredomProvider, LocationType>(
      (p) => p.selectedLocation,
    );
    final selectedEnergy = context.select<BoredomProvider, EnergyLevel>(
      (p) => p.selectedEnergy,
    );
    final chaosMode = context.select<BoredomProvider, bool>((p) => p.chaosMode);
    final rerollsLeft = context.select<BoredomProvider, int>(
      (p) => p.rerollsLeft,
    );
    final streakAtRisk = context.select<BoredomProvider, bool>(
      (p) => p.streakAtRisk,
    );
    final quickWins = context.select<BoredomProvider, bool>(
      (p) => p.quickWinsOnly,
    );
    final favoritesOnly = context.select<BoredomProvider, bool>(
      (p) => p.favoritesOnly,
    );
    final selectedDayPart = context.select<BoredomProvider, DayPart>(
      (p) => p.selectedDayPart,
    );
    final selectedPackId = context.select<BoredomProvider, String>(
      (p) => p.selectedPackId,
    );
    final selectedDifficulty = context.select<BoredomProvider, int>(
      (p) => p.selectedDifficulty,
    );
    final rerollTokens = context.select<BoredomProvider, int>(
      (p) => p.progress.rerollTokens,
    );
    final seenCoachmarks = context.select<BoredomProvider, Set<String>>(
      (p) => p.seenCoachmarks,
    );
    final freezeTokens = context.select<BoredomProvider, int>(
      (p) => p.progress.freezeTokens,
    );
    final isNewUser = context.select<BoredomProvider, bool>((p) => p.isNewUser);
    final currentMission = context.select<BoredomProvider, MissionInstance?>(
      (p) => p.currentMission,
    );
    final lastBackupAt = context.select<BoredomProvider, DateTime?>(
      (p) => p.lastBackupAt,
    );
    final actions = context.read<BoredomProvider>();
    final onThisDayVisible = MemoryService.onThisDay(
      actions.history,
      DateTime.now(),
    ).isNotEmpty;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          // A readable column on tablets instead of edge to edge cards.
          constraints: const BoxConstraints(maxWidth: AppKit.contentMaxWidth),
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
                // Header: brand mark + quick find.
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: pal.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: AppKit.sm),
                    Text(s.brand, style: AppKit.microLabel(context)),
                    const Spacer(),
                    AccessibleIconButton(
                      icon: Icons.search,
                      color: pal.textSecondary,
                      tooltip: s.quickFindTitle,
                      onPressed: () => showQuickFind(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppKit.xl),
                Text.rich(
                  TextSpan(
                    style: AppKit.displayStyle(
                      context,
                      size: AppKit.fsHero,
                      height: 1.02,
                      letterSpacing: -1.2,
                    ),
                    children: [
                      TextSpan(text: _headlineLead(s.headline)),
                      if (s.headline.endsWith('.'))
                        TextSpan(
                          text: '.',
                          style: TextStyle(color: pal.accent),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppKit.sm),
                Text(
                  s.subhead,
                  style: TextStyle(
                    color: pal.textSecondary,
                    fontSize: AppKit.fsSubtitle,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppKit.xl),
                XpBar(progress: progress),
                const SizedBox(height: AppKit.lg),

                // Gentle data-safety nudge, never a blocking warning.
                if (lastBackupAt != null &&
                    DateTime.now().difference(lastBackupAt).inDays >= 30) ...[
                  _BackupAgeBanner(
                    days: DateTime.now().difference(lastBackupAt).inDays,
                    s: s,
                    pal: pal,
                  ),
                  const SizedBox(height: AppKit.md),
                ],

                // Identity before mechanics: who you are in the app right now.
                _RankLine(
                  progress: progress,
                  freezeTokens: freezeTokens,
                  s: s,
                  pal: pal,
                ),
                const SizedBox(height: AppKit.md),

                // A mission left active across tabs is one tap away, not lost.
                if (currentMission != null) ...[
                  _ResumeCard(
                    instance: currentMission,
                    s: s,
                    pal: pal,
                    onOpen: () => showMissionSheet(context).then((_) {
                      if (context.mounted) {
                        _handleCompletion(context, s, actions);
                      }
                    }),
                  ),
                  const SizedBox(height: AppKit.md),
                ],

                // The first minute: one clear action before anything else.
                AppEntrance(
                  child: _MicroHero(
                    onOpen: () => _openMicroAction(context, s, actions),
                  ),
                ),
                Center(
                  child: TextButton.icon(
                    onPressed: () async {
                      final started = await showWouldYouRather(context);
                      if (!context.mounted || started != true) return;
                      await showMissionSheet(context);
                      if (context.mounted) {
                        _handleCompletion(context, s, actions);
                      }
                    },
                    icon: const Icon(Icons.compare_arrows, size: 18),
                    label: Text(s.ratherTitle),
                  ),
                ),
                const SizedBox(height: AppKit.md),

                // Streak-at-risk warning. Hidden for new users on purpose:
                // guilt is the fastest way to lose a first-week user.
                if (streakAtRisk && !isNewUser) ...[
                  AppKit.card(
                    color: pal.surface,
                    border: Border.all(
                      color: pal.warning.withValues(alpha: 0.4),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppKit.lg,
                      vertical: AppKit.md,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 18,
                          color: pal.warning,
                        ),
                        const SizedBox(width: AppKit.md),
                        Expanded(
                          child: Text(
                            s.streakRisk,
                            style: TextStyle(
                              color: pal.warning,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppKit.lg),
                ],

                // Progressive disclosure: a new user sees the hero and today's
                // chips only. Everything else appears after a few real wins or
                // when they ask for it.
                if (!isNewUser || _showAdvanced) ...[
                  AppKit.zone(
                    context: context,
                    title: s.todayZone,
                    children: [
                      _expandable(
                        context: context,
                        id: 'challenge',
                        icon: Icons.bolt_outlined,
                        title: s.dailyChallengeRow,
                        child: RepaintBoundary(
                          child: const DailyChallengeCard(),
                        ),
                      ),
                      _expandable(
                        context: context,
                        id: 'ritual',
                        icon: Icons.auto_awesome_outlined,
                        title: s.ritualTitle,
                        child: const RitualCard(),
                      ),
                      _expandable(
                        context: context,
                        id: 'weekly',
                        icon: Icons.calendar_view_week_outlined,
                        title: s.weeklyChallengeTitle,
                        child: const WeeklyChallengeCard(),
                      ),
                      _expandable(
                        context: context,
                        id: 'prompt',
                        icon: Icons.edit_note_outlined,
                        title: s.dailyPromptTitle,
                        child: const DailyPromptCard(),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppKit.xl),

                  // Filters - collapsed into one expandable card so the screen
                  // does not scroll for miles before reaching the primary action.
                  CoachmarkHost(
                    id: 'packs',
                    message: s.coachmarkPacks,
                    enabled: true,
                    seen: seenCoachmarks,
                    onSeen: (id) => actions.markCoachmarkSeen(id),
                    child: AppKit.card(
                      color: pal.surface,
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(AppKit.rLg),
                            onTap: () =>
                                setState(() => _filtersOpen = !_filtersOpen),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppKit.lg,
                                vertical: AppKit.md,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: pal.surfaceElevated.withValues(
                                        alpha: 0.8,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppKit.rSm,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.tune,
                                      size: 17,
                                      color: pal.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: AppKit.md),
                                  Expanded(
                                    child: Text(
                                      s.filterTitle,
                                      style: TextStyle(
                                        color: pal.textPrimary,
                                        fontSize: AppKit.fsBody,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  AnimatedRotation(
                                    turns: _filtersOpen ? 0.5 : 0,
                                    duration: AppKit.motion(
                                      context,
                                      const Duration(milliseconds: 300),
                                    ),
                                    child: Icon(
                                      Icons.expand_more,
                                      color: pal.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_filtersOpen) ...[
                            const Divider(height: 1),
                            const SizedBox(height: AppKit.lg),
                            SelectorRow<Mood>(
                              title: s.secMood,
                              selected: selectedMood,
                              onChanged: actions.setMood,
                              options: Mood.values
                                  .map(
                                    (m) => SelectorOption(
                                      m,
                                      m.emoji,
                                      s.moodLabel(m),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: AppKit.lg),
                            SelectorRow<TimeBudget>(
                              title: s.secTime,
                              selected: selectedTime,
                              onChanged: actions.setTime,
                              options: TimeBudget.values
                                  .map(
                                    (t) =>
                                        SelectorOption(t, '⏱️', s.timeLabel(t)),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: AppKit.lg),
                            Text(
                              s.dayPartTitle,
                              style: TextStyle(
                                color: pal.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppKit.sm),
                            Wrap(
                              spacing: AppKit.sm,
                              children: [
                                for (final part in DayPart.values)
                                  AppKit.chip(
                                    context,
                                    label: switch (part) {
                                      DayPart.any => s.dayPartAny,
                                      DayPart.morning => s.dayPartMorning,
                                      DayPart.afternoon => s.dayPartAfternoon,
                                      DayPart.evening => s.dayPartEvening,
                                      DayPart.night => s.dayPartNight,
                                    },
                                    selected: selectedDayPart == part,
                                    onTap: () => actions.setDayPart(part),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppKit.lg),
                            SelectorRow<LocationType>(
                              title: s.secLocation,
                              selected: selectedLocation,
                              onChanged: actions.setLocation,
                              options: LocationType.values
                                  .map(
                                    (l) => SelectorOption(
                                      l,
                                      l.emoji,
                                      s.locationLabel(l),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: AppKit.lg),
                            SelectorRow<EnergyLevel>(
                              title: s.secEnergy,
                              selected: selectedEnergy,
                              onChanged: actions.setEnergy,
                              options: EnergyLevel.values
                                  .map(
                                    (e) => SelectorOption(
                                      e,
                                      e.emoji,
                                      s.energyLabel(e),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: AppKit.lg),
                            Text(
                              s.packTitle,
                              style: TextStyle(
                                color: pal.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppKit.sm),
                            Wrap(
                              spacing: AppKit.sm,
                              children: [
                                AppKit.chip(
                                  context,
                                  label: s.packEmpty,
                                  selected: selectedPackId.isEmpty,
                                  onTap: () => actions.setPack(''),
                                ),
                                for (final pack in MissionPackCatalog.all)
                                  AppKit.chip(
                                    context,
                                    label: localizedTitle(
                                      en: pack.title,
                                      id: pack.titleId,
                                      code: s.code,
                                    ),
                                    selected: selectedPackId == pack.id,
                                    onTap: () => actions.setPack(pack.id),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppKit.lg),
                            Text(
                              s.difficultyTitle,
                              style: TextStyle(
                                color: pal.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppKit.sm),
                            Wrap(
                              spacing: AppKit.sm,
                              children: [
                                for (var d = 0; d <= 5; d++)
                                  AppKit.chip(
                                    context,
                                    label: d == 0
                                        ? s.difficultyTitle
                                        : s.difficultyLabel(d),
                                    selected: selectedDifficulty == d,
                                    onTap: () => actions.setDifficulty(d),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppKit.lg),
                            AppKit.toggleRow(
                              context,
                              icon: Icons.bolt,
                              title: s.quickWins,
                              subtitle: s.quickWinsDesc,
                              value: quickWins,
                              onChanged: () => actions.setQuickWins(!quickWins),
                              bare: true,
                            ),
                            const SizedBox(height: AppKit.lg),
                            AppKit.toggleRow(
                              context,
                              icon: Icons.favorite_outline,
                              title: s.favoritesOnlyTitle,
                              subtitle: s.favoritesOnlyDesc,
                              value: favoritesOnly,
                              onChanged: () =>
                                  actions.setFavoritesOnly(!favoritesOnly),
                              bare: true,
                            ),
                            const SizedBox(height: AppKit.lg),
                            AppKit.toggleRow(
                              context,
                              icon: Icons.warning_amber_rounded,
                              title: s.chaosTitle,
                              subtitle: s.chaosDesc,
                              value: chaosMode,
                              onChanged: () => actions.setChaosMode(!chaosMode),
                              bare: true,
                            ),
                            const SizedBox(height: AppKit.lg),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppKit.xl),

                  // Primary action. One accent, no pulse: the hero above is
                  // already the invitation.
                  AppKit.primaryButton(
                    context: context,
                    label: chaosMode ? s.chaosButton : s.boredButton,
                    icon: chaosMode
                        ? Icons.warning_amber_rounded
                        : Icons.casino_outlined,
                    backgroundColor: chaosMode ? pal.danger : null,
                    onPressed: () async {
                      buzzIfEnabled(context);
                      actions.rollMission();
                      if (!context.mounted) return;
                      await showMissionSheet(context);
                      if (!context.mounted) return;
                      _handleCompletion(context, s, actions);
                    },
                  ),
                  _undoChip(context, s, actions),
                  const SizedBox(height: AppKit.sm),
                  Center(
                    child: Column(
                      children: [
                        Text(
                          s.rerollsLeft(rerollsLeft),
                          style: TextStyle(
                            color: pal.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        if (rerollTokens > 0) ...[
                          const SizedBox(height: AppKit.xs),
                          Text(
                            s.rerollTokenBalance(rerollTokens),
                            style: TextStyle(
                              color: pal.accentText,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppKit.lg),

                  AppKit.zone(
                    context: context,
                    title: s.progressZone,
                    children: [
                      _expandable(
                        context: context,
                        id: 'week',
                        icon: Icons.insights_outlined,
                        title: s.weeklySummary,
                        child: RepaintBoundary(
                          child: const WeeklySummaryStrip(),
                        ),
                      ),
                      _expandable(
                        context: context,
                        id: 'plan',
                        icon: Icons.checklist_outlined,
                        title: s.planTitle,
                        child: const PlanBlockCard(),
                      ),
                      if (onThisDayVisible)
                        _expandable(
                          context: context,
                          id: 'memory',
                          icon: Icons.history_toggle_off,
                          title: s.onThisDayTitle,
                          child: const OnThisDayCard(),
                        ),
                      _expandable(
                        context: context,
                        id: 'insights',
                        icon: Icons.psychology_outlined,
                        title: s.insightsTitle,
                        child: const WeeklyInsights(),
                      ),
                    ],
                  ),
                ] else
                  Center(
                    child: TextButton.icon(
                      onPressed: () => setState(() => _showAdvanced = true),
                      icon: const Icon(Icons.expand_more, size: 18),
                      label: Text(s.microMore),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown when the last backup is a month old or older.
class _BackupAgeBanner extends StatelessWidget {
  final int days;
  final AppStrings s;
  final AppPalette pal;

  const _BackupAgeBanner({
    required this.days,
    required this.s,
    required this.pal,
  });

  @override
  Widget build(BuildContext context) {
    return AppKit.card(
      color: pal.warning.withValues(alpha: 0.12),
      border: Border.all(color: pal.warning.withValues(alpha: 0.4)),
      padding: const EdgeInsets.symmetric(
        horizontal: AppKit.md,
        vertical: AppKit.sm,
      ),
      child: Row(
        children: [
          Icon(Icons.save_outlined, size: 16, color: pal.warning),
          const SizedBox(width: AppKit.sm),
          Expanded(
            child: Text(
              s.backupAgeTitle(days),
              style: TextStyle(color: pal.warning, fontSize: AppKit.fsCaption),
            ),
          ),
          TextButton(
            onPressed: () => AppNavigator.goRoute(AppRoute.profile),
            child: Text(s.backupAgeAction),
          ),
        ],
      ),
    );
  }
}

/// Compact identity line: rank, streak, missions and tokens in one quiet row
/// instead of a separate stats card and header chip.
class _RankLine extends StatelessWidget {
  final UserProgress progress;
  final int freezeTokens;
  final AppStrings s;
  final AppPalette pal;

  const _RankLine({
    required this.progress,
    required this.freezeTokens,
    required this.s,
    required this.pal,
  });

  @override
  Widget build(BuildContext context) {
    final tier = BoredomRanks.forXp(progress.totalXp);
    Widget dot(IconData icon, String value, Color color) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(
          value,
          style: TextStyle(
            color: pal.textSecondary,
            fontSize: AppKit.fsCaption,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
    final next = BoredomRanks.xpToNext(progress.totalXp);
    return Row(
      children: [
        Text(tier.emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: AppKit.xs),
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  BoredomRanks.title(progress.totalXp, code: s.code),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: pal.textPrimary,
                    fontSize: AppKit.fsBody,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (next != null) ...[
                const SizedBox(width: AppKit.sm),
                Flexible(
                  child: Text(
                    s.xpToNextRank(next),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: pal.textSecondary,
                      fontSize: AppKit.fsCaption,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: AppKit.sm),
        dot(
          Icons.local_fire_department_outlined,
          '${progress.streakDays}',
          pal.warning,
        ),
        const SizedBox(width: AppKit.sm),
        dot(
          Icons.check_circle_outline,
          '${progress.totalMissionsCompleted}',
          pal.textSecondary,
        ),
        if (freezeTokens > 0) ...[
          const SizedBox(width: AppKit.sm),
          dot(Icons.ac_unit, '$freezeTokens', pal.textSecondary),
        ],
      ],
    );
  }
}

/// Brings an already active mission back into view after a tab switch.
class _ResumeCard extends StatelessWidget {
  final MissionInstance instance;
  final AppStrings s;
  final AppPalette pal;
  final VoidCallback onOpen;

  const _ResumeCard({
    required this.instance,
    required this.s,
    required this.pal,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.md),
      child: Row(
        children: [
          Text(instance.mission.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: AppKit.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.resumeTitle,
                  style: TextStyle(
                    color: pal.textSecondary,
                    fontSize: AppKit.fsCaption,
                  ),
                ),
                Text(
                  localizedTitle(
                    en: instance.mission.title,
                    id: instance.mission.titleId,
                    code: s.code,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: pal.textPrimary,
                    fontSize: AppKit.fsBody,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onOpen, child: Text(s.resumeAction)),
        ],
      ),
    );
  }
}

/// The one action a new user should take: a short mission chosen from a
/// single check-in. Everything else on Home is secondary to this.
///
/// The orb breathes slowly while idle and shrinks a little under a finger,
/// both through the shared motion helper so reduce motion turns them off.
class _MicroHero extends StatefulWidget {
  final VoidCallback onOpen;
  const _MicroHero({required this.onOpen});

  @override
  State<_MicroHero> createState() => _MicroHeroState();
}

class _MicroHeroState extends State<_MicroHero> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    return RepaintBoundary(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppKit.md),
            child: Semantics(
              button: true,
              // The card announces its own visible promise. The action button
              // below keeps the CTA label, so screen readers never hear the
              // same label twice.
              label: s.microHeroTitle,
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () {
                  buzzIfEnabled(context);
                  widget.onOpen();
                },
                onTapDown: (_) => _setPressed(true),
                onTapUp: (_) => _setPressed(false),
                onTapCancel: () => _setPressed(false),
                child: AnimatedScale(
                  scale: _pressed ? 0.98 : 1.0,
                  duration: AppKit.motion(context, AppKit.motionFast),
                  curve: AppKit.easeOut,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _backPaper(context, top: -10, inset: 16, alpha: 0.45),
                      _backPaper(context, top: -5, inset: 8, alpha: 0.7),
                      _frontCard(context, s),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppKit.xl),
          AppKit.primaryButton(
            context: context,
            label: s.microHeroButton,
            icon: Icons.casino_outlined,
            onPressed: () async {
              widget.onOpen();
            },
          ),
        ],
      ),
    );
  }

  /// A sheet of paper peeking above the front card, so the hero reads as a
  /// small deck instead of one flat rectangle. Each sheet keeps a hint of the
  /// accent so the layers stay distinguishable on a dark page.
  Widget _backPaper(
    BuildContext context, {
    required double top,
    required double inset,
    required double alpha,
  }) {
    final pal = context.palette;
    return Positioned(
      top: top,
      left: inset,
      right: inset,
      bottom: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            pal.accent.withValues(alpha: 0.10 * alpha),
            pal.surfaceElevated,
          ),
          borderRadius: BorderRadius.circular(AppKit.rHero),
          border: Border.all(color: pal.hairline),
        ),
      ),
    );
  }

  Widget _frontCard(BuildContext context, AppStrings s) {
    final pal = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppKit.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              pal.accent.withValues(alpha: 0.18),
              pal.surfaceElevated,
            ),
            pal.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(AppKit.rHero),
        border: Border.all(color: pal.accent.withValues(alpha: 0.28)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _DotGridPainter(
                  color: pal.textPrimary.withValues(alpha: 0.05),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: pal.accent,
                      borderRadius: BorderRadius.circular(AppKit.rMd),
                    ),
                    child: Icon(
                      Icons.casino_rounded,
                      color: pal.onAccent,
                      size: 24,
                    ),
                  ),
                  const Spacer(),
                  Text('01', style: AppKit.microLabel(context)),
                ],
              ),
              const SizedBox(height: AppKit.xl + AppKit.xs),
              Text(
                s.microHeroTitle,
                style: AppKit.displayStyle(
                  context,
                  size: AppKit.fsDisplay,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: AppKit.xs),
              Text(
                s.microHeroSubtitle,
                style: TextStyle(
                  color: pal.textSecondary,
                  fontSize: AppKit.fsBody,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Static dot grid used on the hero card: a field-notebook texture drawn once
/// per repaint, so it costs nothing while scrolling.
class _DotGridPainter extends CustomPainter {
  final Color color;
  const _DotGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const gap = 14.0;
    for (double y = 8; y < size.height; y += gap) {
      for (double x = 8; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter old) => old.color != color;
}
