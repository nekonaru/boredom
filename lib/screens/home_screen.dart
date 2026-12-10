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

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  Timer? _midnightTimer;
  Timer? _pulseTimer;
  Timer? _undoTimer;
  DateTime? _undoUntil;
  bool _pulsePrimary = false;
  bool _filtersOpen = false;
  bool _showAdvanced = false;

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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnight();
    // Gentle pulse on the primary action so first-time users notice it.
    _pulseTimer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted || context.motionReduced) return;
      setState(() => _pulsePrimary = true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnightTimer?.cancel();
    _pulseTimer?.cancel();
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
                  Text(
                    '${s.undoAction}  $label',
                    style: TextStyle(
                      color: pal.textPrimary,
                      fontSize: AppKit.fsCaption,
                      fontWeight: FontWeight.bold,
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

  void _scheduleMidnight() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final delay = nextMidnight.difference(now) + const Duration(seconds: 1);
    _midnightTimer = Timer(delay, () {
      if (!mounted) return;
      context.read<BoredomProvider>().refreshIfDayChanged();
      _scheduleMidnight();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleMidnight();
      context.read<BoredomProvider>().refreshIfDayChanged();
    }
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
                // Header: brand + quick find + streak chip.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.brand,
                      style: TextStyle(
                        color: pal.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    AccessibleIconButton(
                      icon: Icons.search,
                      color: pal.textSecondary,
                      tooltip: s.quickFindTitle,
                      onPressed: () => showQuickFind(context),
                    ),
                    if (progress.streakDays > 0)
                      AppKit.card(
                        color: pal.warning.withValues(alpha: 0.15),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppKit.sm,
                          vertical: AppKit.xs,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🔥', style: TextStyle(fontSize: 12)),
                            const SizedBox(width: 4),
                            Text(
                              s.streak(progress.streakDays),
                              style: TextStyle(
                                color: pal.warning,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppKit.xl),
                Text(
                  s.headline,
                  style: TextStyle(
                    color: pal.textPrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: AppKit.xs),
                Text(
                  s.subhead,
                  style: TextStyle(color: pal.textSecondary, fontSize: 16),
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
                _RankLine(progress: progress, s: s, pal: pal),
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
                _MicroHero(onOpen: () => _openMicroAction(context, s, actions)),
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

                // Quick-stats row: streak, freeze tokens, this week - combined
                // into one card so the screen doesn't feel like a wall of data.
                AppKit.card(
                  color: pal.surface,
                  padding: const EdgeInsets.all(AppKit.lg),
                  child: Row(
                    children: [
                      _QuickStat(
                        emoji: '🔥',
                        value: '${progress.streakDays}',
                        label: s.days(progress.streakDays),
                        color: pal.warning,
                      ),
                      const SizedBox(width: AppKit.lg),
                      if (freezeTokens > 0) ...[
                        _QuickStat(
                          emoji: '❄️',
                          value: '$freezeTokens',
                          label: s.freezeTokens,
                          color: pal.success,
                        ),
                        const SizedBox(width: AppKit.lg),
                      ],
                      _QuickStat(
                        emoji: '🎯',
                        value: '${progress.totalMissionsCompleted}',
                        label: s.missionsWord,
                        color: pal.accent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppKit.lg),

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
                        const Text('⚠️', style: TextStyle(fontSize: 18)),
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
                  // Daily challenge - prominent, right under the stats.
                  RepaintBoundary(child: const DailyChallengeCard()),
                  const SizedBox(height: AppKit.xl),

                  // Weekly summary strip.
                  RepaintBoundary(child: const WeeklySummaryStrip()),
                  const SizedBox(height: AppKit.md),
                  const RitualCard(),
                  const SizedBox(height: AppKit.md),
                  const OnThisDayCard(),
                  const SizedBox(height: AppKit.md),
                  const DailyPromptCard(),
                  const SizedBox(height: AppKit.md),
                  const WeeklyChallengeCard(),
                  const SizedBox(height: AppKit.md),
                  const PlanBlockCard(),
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
                                  const Text(
                                    '⚙️',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                  const SizedBox(width: AppKit.md),
                                  Expanded(
                                    child: Text(
                                      s.filterTitle,
                                      style: TextStyle(
                                        color: pal.textPrimary,
                                        fontSize: 13,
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
                              emoji: '⚡',
                              title: s.quickWins,
                              subtitle: s.quickWinsDesc,
                              value: quickWins,
                              onChanged: () => actions.setQuickWins(!quickWins),
                            ),
                            const SizedBox(height: AppKit.lg),
                            AppKit.toggleRow(
                              context,
                              emoji: '❤️',
                              title: s.favoritesOnlyTitle,
                              subtitle: s.favoritesOnlyDesc,
                              value: favoritesOnly,
                              onChanged: () =>
                                  actions.setFavoritesOnly(!favoritesOnly),
                            ),
                            const SizedBox(height: AppKit.lg),
                            AppKit.toggleRow(
                              context,
                              emoji: '☢️',
                              title: s.chaosTitle,
                              subtitle: s.chaosDesc,
                              value: chaosMode,
                              onChanged: () => actions.setChaosMode(!chaosMode),
                            ),
                            const SizedBox(height: AppKit.lg),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppKit.xl),

                  // Primary action - pulsed so it invites a tap.
                  AppKit.pulseWrapper(
                    pulse: _pulsePrimary,
                    duration: context.motionReduced
                        ? Duration.zero
                        : const Duration(seconds: 2),
                    child: AppKit.primaryButton(
                      context: context,
                      label:
                          '${chaosMode ? '☢️ ' : '🎲 '}${chaosMode ? s.chaosButton : s.boredButton}',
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
                            style: TextStyle(color: pal.accent, fontSize: 11),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppKit.lg),

                  // Weekly insights - shown only when there is enough history,
                  // and placed at the bottom so it never crowds the primary action.
                  RepaintBoundary(child: const WeeklyInsights()),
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
          const Text('💾', style: TextStyle(fontSize: 16)),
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

/// Compact identity line: current rank and the distance to the next one.
class _RankLine extends StatelessWidget {
  final UserProgress progress;
  final AppStrings s;
  final AppPalette pal;

  const _RankLine({required this.progress, required this.s, required this.pal});

  @override
  Widget build(BuildContext context) {
    final tier = BoredomRanks.forXp(progress.totalXp);
    final next = BoredomRanks.xpToNext(progress.totalXp);
    return Row(
      children: [
        Text(tier.emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: AppKit.xs),
        Text(
          BoredomRanks.title(progress.totalXp, code: s.code),
          style: TextStyle(
            color: pal.textPrimary,
            fontSize: AppKit.fsBody,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (next != null) ...[
          const SizedBox(width: AppKit.sm),
          Expanded(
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

class _MicroHeroState extends State<_MicroHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathe;
  bool _pressed = false;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    // Duration is set in didChangeDependencies, where reading motion
    // settings is allowed.
    _breathe = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = context.motionReduced;
    if (reduced == _reduced) return;
    _reduced = reduced;
    if (reduced) {
      _breathe.stop();
      _breathe.value = 0;
    } else {
      _breathe.duration = AppKit.motion(
        context,
        const Duration(milliseconds: 2400),
      );
      _breathe.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breathe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final scale = _pressed ? 0.97 : 1.0;
    // The signature moment of the app: one big orb, not another card.
    return RepaintBoundary(
      child: Column(
        children: [
          Semantics(
            button: true,
            // The orb announces its own visible promise. The action button
            // below keeps the CTA label, so screen readers never hear the
            // same label twice.
            label: s.microHeroTitle,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: widget.onOpen,
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              child: AnimatedBuilder(
                animation: _breathe,
                builder: (context, child) {
                  final breath = 1.0 + 0.02 * _breathe.value;
                  return Transform.scale(scale: scale * breath, child: child);
                },
                child: Container(
                  width: 196,
                  height: 196,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        pal.accent,
                        pal.accent.withValues(alpha: 0.55),
                        pal.surface,
                      ],
                      stops: const [0.0, 0.72, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: pal.accent.withValues(alpha: 0.35),
                        blurRadius: 32,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🎲', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: AppKit.xs),
                      Text(
                        s.microHeroTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        s.microHeroSubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: AppKit.fsCaption,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppKit.lg),
          AppKit.primaryButton(
            context: context,
            label: s.microHeroButton,
            onPressed: () async {
              widget.onOpen();
            },
          ),
        ],
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;
  final Color color;

  const _QuickStat({
    required this.emoji,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(color: context.palette.textSecondary, fontSize: 11),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
