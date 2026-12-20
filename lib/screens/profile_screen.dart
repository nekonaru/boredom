import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/mission.dart';
import '../models/boredom_rank.dart';
import '../models/custom_mission.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../services/app_navigator.dart';
import '../services/internal_router.dart';
import 'onboarding_screen.dart';
import '../utils/app_theme.dart';
import '../widgets/kit.dart';
import '../widgets/xp_bar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final progress = context.select<BoredomProvider, UserProgress>(
      (p) => p.progress,
    );
    final rerollsLeft = context.select<BoredomProvider, int>(
      (p) => p.rerollsLeft,
    );
    final hapticsEnabled = context.select<BoredomProvider, bool>(
      (p) => p.hapticsEnabled,
    );
    final reminderEnabled = context.select<BoredomProvider, bool>(
      (p) => p.reminderEnabled,
    );
    final reminderTime = context.select<BoredomProvider, int>(
      (p) => p.reminderHour * 60 + p.reminderMinute,
    );
    final muted = context.select<BoredomProvider, Set<String>>(
      (p) => p.mutedCategories,
    );
    final isIndonesian = context.select<LanguageProvider, bool>(
      (p) => p.isIndonesian,
    );
    final themeMode = context.select<ThemeProvider, ThemeModeKind>(
      (p) => p.themeMode,
    );
    final fontScale = context.select<ThemeProvider, double>((p) => p.fontScale);
    final reduceMotion = context.select<ThemeProvider, bool>(
      (p) => p.reduceMotion,
    );
    final accentIndex = context.select<ThemeProvider, int>(
      (p) => p.accentIndex,
    );
    final provider = context.read<BoredomProvider>();

    return SafeArea(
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
              Text(
                s.profileTitle,
                style: TextStyle(
                  color: pal.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppKit.xl),
              AppKit.card(
                color: pal.surface,
                padding: const EdgeInsets.all(AppKit.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    XpBar(progress: progress),
                    const SizedBox(height: AppKit.md),
                    _RankRow(progress: progress, code: s.code),
                    const SizedBox(height: AppKit.lg),
                    const Divider(height: 1, thickness: 1),
                    const SizedBox(height: AppKit.lg),
                    Row(
                      children: [
                        Expanded(
                          child: _ProfileStat(
                            icon: Icons.gps_fixed,
                            value: '${progress.totalMissionsCompleted}',
                            label: s.missionsWord,
                            color: pal.accentText,
                          ),
                        ),
                        Expanded(
                          child: _ProfileStat(
                            icon: Icons.local_fire_department_outlined,
                            value: s.days(progress.streakDays),
                            label: s.mActiveStreak,
                            color: pal.warning,
                          ),
                        ),
                        Expanded(
                          child: _ProfileStat(
                            icon: Icons.bolt,
                            value: '${progress.totalXp}',
                            label: s.mTotalXp,
                            color: pal.success,
                          ),
                        ),
                        Expanded(
                          child: _ProfileStat(
                            icon: Icons.casino_outlined,
                            value: '$rerollsLeft/$kMaxRerollsPerDay',
                            label: s.mRerollsToday,
                            color: pal.accentText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppKit.lg),
              AppKit.card(
                color: pal.surface,
                padding: const EdgeInsets.all(AppKit.lg),
                child: Row(
                  children: [
                    Icon(Icons.ac_unit, size: 22, color: pal.accentText),
                    const SizedBox(width: AppKit.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.freezeTitle} · ${progress.freezeTokens}',
                            style: TextStyle(
                              color: pal.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: AppKit.xs),
                          Text(
                            s.freezeDesc(progress.freezeTokens),
                            style: TextStyle(
                              color: pal.textSecondary,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppKit.xxl),
              _AppearanceSection(
                s: s,
                pal: pal,
                themeMode: themeMode,
                fontScale: fontScale,
                reduceMotion: reduceMotion,
                accentIndex: accentIndex,
                hapticsEnabled: hapticsEnabled,
                provider: provider,
              ),
              const SizedBox(height: AppKit.xxl),
              _LanguageSection(
                s: s,
                pal: pal,
                isIndonesian: isIndonesian,
                provider: provider,
              ),
              const SizedBox(height: AppKit.xxl),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const OnboardingScreen(popOnFinish: true),
                    ),
                  );
                },
                icon: const Icon(Icons.help_outline, size: 18),
                label: Text(s.replayOnboarding),
                style: OutlinedButton.styleFrom(
                  foregroundColor: pal.accent,
                  side: BorderSide(color: pal.accent),
                  padding: const EdgeInsets.symmetric(vertical: AppKit.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppKit.rPill),
                  ),
                ),
              ),
              const SizedBox(height: AppKit.xxl),
              _ReminderSection(
                s: s,
                pal: pal,
                reminderEnabled: reminderEnabled,
                reminderTime: reminderTime,
                quietEnabled: context.select<BoredomProvider, bool>(
                  (p) => p.quietEnabled,
                ),
                quietStart: context.select<BoredomProvider, int>(
                  (p) => p.quietStart,
                ),
                quietEnd: context.select<BoredomProvider, int>(
                  (p) => p.quietEnd,
                ),
                provider: provider,
                onPickTime: () => _pickReminderTime(context, s, provider),
                onPickQuiet: (start) =>
                    _pickQuietTime(context, provider, start: start),
              ),
              const SizedBox(height: AppKit.xxl),
              _DefaultsSection(s: s, pal: pal, provider: provider),
              const SizedBox(height: AppKit.xxl),
              AppDisclosure(
                title: s.moreSettings,
                icon: Icons.settings_outlined,
                children: [
                  _NavigationSection(s: s, pal: pal, provider: provider),
                  const SizedBox(height: AppKit.lg),
                  _MutedSection(
                    s: s,
                    pal: pal,
                    muted: muted,
                    provider: provider,
                  ),
                  const SizedBox(height: AppKit.lg),
                  _CustomCategoriesSection(s: s, pal: pal, provider: provider),
                ],
              ),
              const SizedBox(height: AppKit.xxl),
              _BackupSection(
                s: s,
                pal: pal,
                provider: provider,
                onImport: () => _showImportDialog(context, s, provider),
              ),
              const SizedBox(height: AppKit.xxl),
              _AboutSection(s: s, pal: pal),
              const SizedBox(height: AppKit.xxl),
              AppKit.outlineButton(
                context: context,
                label: s.resetBtn,
                foregroundColor: pal.danger,
                onPressed: () async => _confirmReset(context, s, provider),
              ),
              const SizedBox(height: AppKit.xxl),
              Center(
                child: Text(
                  '${s.versionFooter(kAppVersion)} · github.com/nekonaru/boredom',
                  style: TextStyle(
                    color: pal.textSecondary.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pickReminderTime(
    BuildContext context,
    AppStrings s,
    BoredomProvider provider,
  ) {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: provider.reminderHour,
        minute: provider.reminderMinute,
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    ).then((picked) {
      if (picked == null) return;
      provider.setReminderTime(picked.hour, picked.minute);
    });
  }

  void _pickQuietTime(
    BuildContext context,
    BoredomProvider provider, {
    required bool start,
  }) {
    final minutes = start ? provider.quietStart : provider.quietEnd;
    showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    ).then((picked) {
      if (picked == null) return;
      final value = picked.hour * 60 + picked.minute;
      provider.setQuietHours(
        start: start ? value : null,
        end: start ? null : value,
      );
    });
  }

  Future<bool> showConfirmImport(
    BuildContext context,
    AppStrings s,
    String message,
  ) async {
    final pal = context.palette;
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: pal.surfaceElevated,
            title: Text(
              s.importPreviewTitle,
              style: TextStyle(color: pal.textPrimary, fontSize: 17),
            ),
            content: Text(
              message,
              style: TextStyle(color: pal.textSecondary, fontSize: 13),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(s.dialogCancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(s.backupImport),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _showImportDialog(
    BuildContext context,
    AppStrings s,
    BoredomProvider provider,
  ) async {
    final pal = context.palette;
    // Disposed after the dialog closes. The controller used to leak on
    // every open.
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pal.surfaceElevated,
        title: Text(
          s.backupImport,
          style: TextStyle(color: pal.textPrimary, fontSize: 17),
        ),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          decoration: InputDecoration(hintText: s.backupPasteHint),
          style: TextStyle(color: pal.textPrimary, fontSize: 12),
        ),
        actions: [
          TextButton(
            // Pops through the dialog's own context. Using the outer
            // ProfileScreen context meant a second pop could dismiss the
            // app's only route and close it.
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(s.dialogCancel),
          ),
          TextButton(
            onPressed: () async {
              final preview = provider.backupPreview(ctrl.text);
              final confirmed =
                  preview.isEmpty ||
                  await showConfirmImport(
                    dialogContext,
                    s,
                    '$s.importPreviewBody\n$preview',
                  );
              if (!confirmed) return;
              final ok = await provider.importBackup(ctrl.text);
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(ok ? s.backupRestored : s.backupInvalid),
                ),
              );
            },
            child: Text(s.backupImport),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  void _confirmReset(
    BuildContext context,
    AppStrings s,
    BoredomProvider provider,
  ) {
    final pal = context.palette;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: pal.surfaceElevated,
        title: Text(s.resetTitle, style: TextStyle(color: pal.textPrimary)),
        content: Text(s.resetBody, style: TextStyle(color: pal.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(s.dialogCancel),
          ),
          TextButton(
            onPressed: () async {
              // Awaited so the reset really lands before the dialog closes.
              final navigator = Navigator.of(dialogContext);
              await provider.resetProgress();
              if (dialogContext.mounted) navigator.pop();
            },
            child: Text(s.resetConfirm, style: TextStyle(color: pal.danger)),
          ),
        ],
      ),
    );
  }
}

/// Appearance: theme toggle, accent swatches, haptics.
class _AppearanceSection extends StatelessWidget {
  final AppStrings s;
  final AppPalette pal;
  final ThemeModeKind themeMode;
  final double fontScale;
  final bool reduceMotion;
  final int accentIndex;
  final bool hapticsEnabled;
  final BoredomProvider provider;

  const _AppearanceSection({
    required this.s,
    required this.pal,
    required this.themeMode,
    required this.fontScale,
    required this.reduceMotion,
    required this.accentIndex,
    required this.hapticsEnabled,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppKit.sectionHeader(context, s, title: s.appearanceTitle),
        const SizedBox(height: AppKit.md),
        AppKit.card(
          color: pal.surface,
          padding: const EdgeInsets.all(AppKit.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.themeModeTitle,
                style: TextStyle(color: pal.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: AppKit.sm),
              Wrap(
                spacing: AppKit.sm,
                children: [
                  for (final mode in ThemeModeKind.values)
                    _ThemeChip(
                      label: switch (mode) {
                        ThemeModeKind.system => s.themeSystem,
                        ThemeModeKind.light => s.themeLight,
                        ThemeModeKind.dark => s.themeDark,
                        ThemeModeKind.black => s.themeBlack,
                      },
                      selected: mode == themeMode,
                      onTap: () =>
                          context.read<ThemeProvider>().setThemeMode(mode),
                    ),
                ],
              ),
              const SizedBox(height: AppKit.lg),
              Text(
                s.fontScaleTitle,
                style: TextStyle(color: pal.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: AppKit.sm),
              SegmentedButton<double>(
                segments: [
                  ButtonSegment(value: 0.9, label: Text(s.fontScaleSmall)),
                  ButtonSegment(value: 1.0, label: Text(s.fontScaleNormal)),
                  ButtonSegment(value: 1.15, label: Text(s.fontScaleLarge)),
                ],
                selected: {fontScale},
                onSelectionChanged: (selected) async {
                  await context.read<ThemeProvider>().setFontScale(
                    selected.first,
                  );
                },
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(height: AppKit.lg),
              AppKit.toggleRow(
                context,
                icon: Icons.motion_photos_off,
                title: s.reduceMotionTitle,
                subtitle: s.reduceMotionDesc,
                value: reduceMotion,
                onChanged: () => context.read<ThemeProvider>().setReduceMotion(
                  !reduceMotion,
                ),
              ),
              const SizedBox(height: AppKit.md),
              Text(
                s.accentTitle,
                style: TextStyle(color: pal.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: AppKit.sm),
              Row(
                children: List.generate(
                  ThemeProvider.accents.length,
                  (i) => Padding(
                    padding: const EdgeInsets.only(right: AppKit.md),
                    child: Semantics(
                      label: s.accentName(i),
                      selected: i == accentIndex,
                      inMutuallyExclusiveGroup: true,
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppKit.rLg),
                        onTap: () => context.read<ThemeProvider>().setAccent(i),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ThemeProvider.accents[i],
                            border: Border.all(
                              color: i == accentIndex
                                  ? pal.textPrimary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: i == accentIndex
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppKit.lg),
              AppKit.toggleRow(
                context,
                icon: Icons.vibration,
                title: s.hapticsTitle,
                subtitle: s.hapticsDesc,
                value: hapticsEnabled,
                onChanged: () => provider.setHapticsEnabled(!hapticsEnabled),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Language toggle + replay onboarding.
class _LanguageSection extends StatelessWidget {
  final AppStrings s;
  final AppPalette pal;
  final bool isIndonesian;
  final BoredomProvider provider;

  const _LanguageSection({
    required this.s,
    required this.pal,
    required this.isIndonesian,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppKit.sectionHeader(context, s, title: s.languageTitle),
        const SizedBox(height: AppKit.md),
        AppKit.card(
          color: pal.surface,
          padding: const EdgeInsets.symmetric(
            horizontal: AppKit.lg,
            vertical: AppKit.xs,
          ),
          child: Row(
            children: [
              Icon(Icons.translate, size: 20, color: pal.textSecondary),
              const SizedBox(width: AppKit.md),
              Expanded(
                child: Text(
                  isIndonesian ? s.languageIndonesian : s.languageEnglish,
                  style: TextStyle(color: pal.textPrimary, fontSize: 14),
                ),
              ),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('EN')),
                  ButtonSegment(value: true, label: Text('ID')),
                ],
                selected: {isIndonesian},
                onSelectionChanged: (selected) async {
                  await context.read<LanguageProvider>().setLocale(
                    Locale(selected.first ? 'id' : 'en'),
                  );
                  // Android channel labels cannot change in place, so the
                  // reminder moves to the new language's channel.
                  if (context.mounted) {
                    await context.read<BoredomProvider>().rescheduleReminder();
                  }
                },
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Reminder toggle + time picker.
class _ReminderSection extends StatelessWidget {
  final AppStrings s;
  final AppPalette pal;
  final bool reminderEnabled;
  final int reminderTime;
  final bool quietEnabled;
  final int quietStart;
  final int quietEnd;
  final BoredomProvider provider;
  final VoidCallback onPickTime;
  final ValueChanged<bool> onPickQuiet;

  const _ReminderSection({
    required this.s,
    required this.pal,
    required this.reminderEnabled,
    required this.reminderTime,
    required this.quietEnabled,
    required this.quietStart,
    required this.quietEnd,
    required this.provider,
    required this.onPickTime,
    required this.onPickQuiet,
  });

  static String _hhmm(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppKit.sectionHeader(context, s, title: s.remindersTitle),
        const SizedBox(height: AppKit.md),
        Container(
          padding: const EdgeInsets.all(AppKit.lg),
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: BorderRadius.circular(AppKit.rLg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.remindersTitle,
                          style: TextStyle(
                            color: pal.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          s.remindersDesc,
                          style: TextStyle(
                            color: pal.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: reminderEnabled,
                    onChanged: (v) async {
                      final ok = await provider.setReminder(v);
                      if (!context.mounted) return;
                      if (v && !ok) {
                        // Guidance, not a silent failure: without a plugin
                        // the app cannot open the system settings itself.
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            duration: const Duration(seconds: 6),
                            content: Text(s.reminderBlockedSettings),
                          ),
                        );
                      }
                    },
                    activeThumbColor: pal.accent,
                  ),
                ],
              ),
              if (reminderEnabled) ...[
                const SizedBox(height: AppKit.sm),
                OutlinedButton.icon(
                  onPressed: onPickTime,
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(_hhmm(reminderTime)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: pal.accent,
                    side: BorderSide(color: pal.accent),
                  ),
                ),
              ],
              const SizedBox(height: AppKit.md),
              const Divider(height: 1),
              const SizedBox(height: AppKit.md),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.quietTitle,
                          style: TextStyle(
                            color: pal.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          s.quietDesc,
                          style: TextStyle(
                            color: pal.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: quietEnabled,
                    onChanged: (v) async {
                      await provider.setQuietHours(enabled: v);
                      if (!context.mounted) return;
                      if (v &&
                          provider.isQuietAt(
                            provider.reminderHour * 60 +
                                provider.reminderMinute,
                          )) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(s.quietSkipped)));
                      }
                    },
                    activeThumbColor: pal.accent,
                  ),
                ],
              ),
              if (quietEnabled) ...[
                const SizedBox(height: AppKit.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => onPickQuiet(true),
                        icon: const Icon(Icons.bedtime_outlined, size: 16),
                        label: Text('${s.quietFrom} ${_hhmm(quietStart)}'),
                      ),
                    ),
                    const SizedBox(width: AppKit.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => onPickQuiet(false),
                        icon: const Icon(Icons.wb_sunny_outlined, size: 16),
                        label: Text('${s.quietTo} ${_hhmm(quietEnd)}'),
                      ),
                    ),
                  ],
                ),
                if (provider.isQuietAt(reminderTime))
                  Padding(
                    padding: const EdgeInsets.only(top: AppKit.xs),
                    child: Text(
                      s.quietSkipped,
                      style: TextStyle(color: pal.warning, fontSize: 11),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Muted categories filter chips.
class _DefaultsSection extends StatelessWidget {
  final AppStrings s;
  final AppPalette pal;
  final BoredomProvider provider;

  const _DefaultsSection({
    required this.s,
    required this.pal,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final defaultMood = context.select<BoredomProvider, Mood>(
      (p) => p.defaultMood,
    );
    final defaultTime = context.select<BoredomProvider, TimeBudget>(
      (p) => p.defaultTime,
    );
    final defaultLocation = context.select<BoredomProvider, LocationType>(
      (p) => p.defaultLocation,
    );
    final defaultEnergy = context.select<BoredomProvider, EnergyLevel>(
      (p) => p.defaultEnergy,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppKit.sectionHeader(context, s, title: s.defaultsTitle),
        const SizedBox(height: AppKit.xs),
        Text(
          s.defaultsDesc,
          style: TextStyle(color: pal.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: AppKit.md),
        AppKit.card(
          color: pal.surface,
          padding: const EdgeInsets.all(AppKit.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DefaultRow(
                label: s.secMood,
                child: Wrap(
                  spacing: AppKit.xs,
                  children: Mood.values.map((m) {
                    return ChoiceChip(
                      label: Text('${m.emoji} ${s.moodLabel(m)}'),
                      selected: defaultMood == m,
                      onSelected: (_) => provider.setDefaults(mood: m),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppKit.md),
              _DefaultRow(
                label: s.secTime,
                child: Wrap(
                  spacing: AppKit.xs,
                  children: TimeBudget.values.map((t) {
                    return ChoiceChip(
                      label: Text(s.timeLabel(t)),
                      selected: defaultTime == t,
                      onSelected: (_) => provider.setDefaults(time: t),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppKit.md),
              _DefaultRow(
                label: s.secLocation,
                child: Wrap(
                  spacing: AppKit.xs,
                  children: LocationType.values.map((l) {
                    return ChoiceChip(
                      label: Text('${l.emoji} ${s.locationLabel(l)}'),
                      selected: defaultLocation == l,
                      onSelected: (_) => provider.setDefaults(location: l),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppKit.md),
              _DefaultRow(
                label: s.secEnergy,
                child: Wrap(
                  spacing: AppKit.xs,
                  children: EnergyLevel.values.map((e) {
                    return ChoiceChip(
                      label: Text('${e.emoji} ${s.energyLabel(e)}'),
                      selected: defaultEnergy == e,
                      onSelected: (_) => provider.setDefaults(energy: e),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppKit.md),
              _DefaultRow(
                label: s.undoWindowTitle,
                child: Wrap(
                  spacing: AppKit.xs,
                  children: [5, 15, 30].map((minutes) {
                    return ChoiceChip(
                      label: Text(s.undoMinutes(minutes)),
                      selected: provider.undoWindow.inMinutes == minutes,
                      onSelected: (_) => provider.setUndoMinutes(minutes),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NavigationSection extends StatelessWidget {
  final AppStrings s;
  final AppPalette pal;
  final BoredomProvider provider;

  const _NavigationSection({
    required this.s,
    required this.pal,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final collection = context.select<BoredomProvider, bool>(
      (p) => p.showCollectionTab,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppKit.sectionHeader(context, s, title: s.quickLinksTitle),
        const SizedBox(height: AppKit.xs),
        Text(
          s.quickLinksDesc,
          style: TextStyle(color: pal.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: AppKit.md),
        Wrap(
          spacing: AppKit.sm,
          runSpacing: AppKit.sm,
          children: [
            AppKit.outlineButton(
              context: context,
              label: s.navHome,
              onPressed: () async {
                AppNavigator.goRoute(AppRoute.home);
              },
            ),
            AppKit.outlineButton(
              context: context,
              label: s.navMissions,
              onPressed: () async {
                AppNavigator.goRoute(AppRoute.missions);
              },
            ),
            AppKit.outlineButton(
              context: context,
              label: s.navStats,
              onPressed: () async {
                AppNavigator.goRoute(AppRoute.stats);
              },
            ),
            AppKit.outlineButton(
              context: context,
              label: s.navAchievements,
              onPressed: () async {
                AppNavigator.goRoute(AppRoute.achievements);
              },
            ),
            if (collection)
              AppKit.outlineButton(
                context: context,
                label: s.navCollection,
                onPressed: () async {
                  AppNavigator.goRoute(AppRoute.collection);
                },
              ),
            AppKit.outlineButton(
              context: context,
              label: s.navProfile,
              onPressed: () async {
                AppNavigator.goRoute(AppRoute.profile);
              },
            ),
          ],
        ),
        const SizedBox(height: AppKit.lg),
        AppKit.toggleRow(
          context,
          icon: Icons.collections_bookmark_outlined,
          title: s.showCollectionTabTitle,
          subtitle: s.showCollectionTabDesc,
          value: collection,
          onChanged: () => provider.setShowCollectionTab(!collection),
        ),
      ],
    );
  }
}

class _DefaultRow extends StatelessWidget {
  final String label;
  final Widget child;
  const _DefaultRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: context.palette.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppKit.xs),
        child,
      ],
    );
  }
}

class _MutedSection extends StatelessWidget {
  final AppStrings s;
  final AppPalette pal;
  final Set<String> muted;
  final BoredomProvider provider;

  const _MutedSection({
    required this.s,
    required this.pal,
    required this.muted,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppKit.sectionHeader(context, s, title: s.mutedCategories),
        const SizedBox(height: AppKit.xs),
        Text(
          s.mutedDesc,
          style: TextStyle(color: pal.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: AppKit.md),
        Wrap(
          spacing: AppKit.sm,
          runSpacing: AppKit.sm,
          children: MissionCategory.values
              .where((c) => c != MissionCategory.chaos)
              .map((c) {
                final isMuted = muted.contains(c.name);
                return FilterChip(
                  label: Text(c.labelFor(s.code)),
                  selected: isMuted,
                  showCheckmark: false,
                  avatar: Icon(
                    isMuted ? Icons.visibility_off : Icons.visibility,
                    size: 16,
                    color: isMuted ? pal.warning : pal.textSecondary,
                  ),
                  backgroundColor: pal.surface,
                  selectedColor: pal.warning.withValues(alpha: 0.18),
                  labelStyle: TextStyle(
                    color: isMuted ? pal.warning : pal.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (v) async {
                    final changed = await provider.toggleCategoryMuted(c);
                    if (!changed && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.muteLastBlocked)),
                      );
                    }
                  },
                );
              })
              .toList(),
        ),
      ],
    );
  }
}

/// Custom categories management.
class _CustomCategoriesSection extends StatelessWidget {
  final AppStrings s;
  final AppPalette pal;
  final BoredomProvider provider;

  const _CustomCategoriesSection({
    required this.s,
    required this.pal,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final categories = context.select<BoredomProvider, List<CustomCategory>>(
      (p) => p.customCategories,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppKit.sectionHeader(context, s, title: s.customCategoriesTitle),
        const SizedBox(height: AppKit.xs),
        Text(
          s.customCategoriesDesc,
          style: TextStyle(color: pal.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: AppKit.md),
        if (categories.isEmpty)
          Text(
            s.customCategoriesEmpty,
            style: TextStyle(color: pal.textSecondary, fontSize: 12),
          )
        else
          Wrap(
            spacing: AppKit.sm,
            runSpacing: AppKit.sm,
            children: categories.map((c) {
              return Chip(
                avatar: Text(c.emoji, style: const TextStyle(fontSize: 14)),
                label: Text(c.name),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () => provider.deleteCustomCategory(c.id),
              );
            }).toList(),
          ),
        const SizedBox(height: AppKit.md),
        OutlinedButton.icon(
          onPressed: () async {
            final ctrl = TextEditingController();
            final ok = await showDialog<String>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: Text(s.customCategoriesAdd),
                content: TextField(
                  controller: ctrl,
                  decoration: InputDecoration(hintText: s.categoryNameHint),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(null),
                    child: Text(s.dialogCancel),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(ctrl.text),
                    child: Text(s.dialogSave),
                  ),
                ],
              ),
            );
            if (ok != null && ok.trim().isNotEmpty) {
              await provider.addCustomCategory(ok.trim());
            }
            ctrl.dispose();
          },
          icon: const Icon(Icons.add, size: 18),
          label: Text(s.customCategoriesAdd),
        ),
      ],
    );
  }
}

/// Backup export / import.
class _BackupSection extends StatelessWidget {
  final AppStrings s;
  final AppPalette pal;
  final BoredomProvider provider;
  final VoidCallback onImport;

  const _BackupSection({
    required this.s,
    required this.pal,
    required this.provider,
    required this.onImport,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppKit.sectionHeader(context, s, title: s.backupTitle),
        const SizedBox(height: AppKit.xs),
        Text(
          s.backupDesc,
          style: TextStyle(color: pal.textSecondary, fontSize: 13, height: 1.5),
        ),
        const SizedBox(height: AppKit.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final text = await provider.exportBackup();
                  await Clipboard.setData(ClipboardData(text: text));
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(s.backupCopied)));
                  }
                },
                icon: const Icon(Icons.upload_outlined, size: 18),
                label: Text(s.backupExport),
                style: OutlinedButton.styleFrom(
                  foregroundColor: pal.accent,
                  side: BorderSide(color: pal.accent),
                  padding: const EdgeInsets.symmetric(vertical: AppKit.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppKit.rPill),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppKit.md),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onImport,
                icon: const Icon(Icons.download_outlined, size: 18),
                label: Text(s.backupImport),
                style: OutlinedButton.styleFrom(
                  foregroundColor: pal.accent,
                  side: BorderSide(color: pal.accent),
                  padding: const EdgeInsets.symmetric(vertical: AppKit.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppKit.rPill),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// About text + version footer.
class _AboutSection extends StatelessWidget {
  final AppStrings s;
  final AppPalette pal;

  const _AboutSection({required this.s, required this.pal});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppKit.sectionHeader(context, s, title: s.aboutTitle),
        const SizedBox(height: AppKit.xs),
        Text(
          s.aboutBody,
          style: TextStyle(color: pal.textSecondary, fontSize: 13, height: 1.5),
        ),
      ],
    );
  }
}

/// Compact inline stat used inside the hero card.
class _ProfileStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _ProfileStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(height: AppKit.xs),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: pal.textSecondary, fontSize: 10),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Cosmetic rank strip. Purely derived from lifetime XP, so it cannot go
/// out of sync with saved progress.
class _RankRow extends StatelessWidget {
  final UserProgress progress;
  final String code;
  const _RankRow({required this.progress, required this.code});

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final s = context.str;
    final tier = BoredomRanks.forXp(progress.totalXp);
    final next = BoredomRanks.xpToNext(progress.totalXp);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppKit.md,
        vertical: AppKit.sm,
      ),
      decoration: BoxDecoration(
        color: pal.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppKit.rMd),
      ),
      child: Row(
        children: [
          Text(tier.emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: AppKit.sm),
          Text(
            BoredomRanks.title(progress.totalXp, code: code),
            style: TextStyle(
              color: pal.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Text(
            next == null ? s.rankMaxed : s.rankToNext(next),
            style: TextStyle(color: pal.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// One selectable theme mode chip. Uses a semantic label so screen readers
/// announce the choice instead of reading only the short text.
class _ThemeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ThemeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppKit.rPill),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppKit.md,
            vertical: AppKit.sm,
          ),
          decoration: BoxDecoration(
            color: selected
                ? pal.accent.withValues(alpha: 0.2)
                : pal.surfaceElevated,
            borderRadius: BorderRadius.circular(AppKit.rPill),
            border: Border.all(
              color: selected
                  ? pal.accent
                  : pal.textSecondary.withValues(alpha: 0.25),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? pal.accentText : pal.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
