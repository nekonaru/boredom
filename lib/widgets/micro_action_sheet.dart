import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/journal_entry.dart';
import '../models/mission.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/app_theme.dart';
import '../utils/feedback.dart';
import 'kit.dart';

/// Opens the 60-second flow: a one-tap check-in, one short mission, an
/// optional timer, and a one-tap confirmation.
///
/// Returns true when the user completed a mission, so the caller can run the
/// usual XP celebration and undo handling.
Future<bool?> showMicroActionSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _MicroActionSheet(),
  );
}

class _MicroActionSheet extends StatefulWidget {
  const _MicroActionSheet();

  @override
  State<_MicroActionSheet> createState() => _MicroActionSheetState();
}

class _MicroActionSheetState extends State<_MicroActionSheet> {
  Mission? _mission;
  Mood _mood = Mood.normal;
  Timer? _timer;
  int _secondsLeft = 0;
  bool _started = false;
  bool _submitting = false;
  bool _reflecting = false;
  JournalMood _feel = JournalMood.great;
  final _note = TextEditingController();

  @override
  void dispose() {
    _timer?.cancel();
    _note.dispose();
    super.dispose();
  }

  void _pick(BuildContext context, Mood mood) {
    final provider = context.read<BoredomProvider>();
    final mission = provider.startMicroAction(mood);
    if (mission == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.str.microBusy)));
      return;
    }
    setState(() {
      _mood = mood;
      _mission = mission;
      _secondsLeft = mission.maxTime.minutes * 60;
      _started = false;
    });
  }

  void _reroll(BuildContext context) {
    final provider = context.read<BoredomProvider>();
    provider.dismissMission();
    _timer?.cancel();
    final mission = provider.startMicroAction(_mood);
    if (mission == null) return;
    setState(() {
      _mission = mission;
      _secondsLeft = mission.maxTime.minutes * 60;
      _started = false;
    });
  }

  void _startTimer() {
    if (_started) return;
    _timer?.cancel();
    setState(() => _started = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_secondsLeft > 0) _secondsLeft--;
        if (_secondsLeft == 0) timer.cancel();
      });
    });
  }

  Future<void> _finish(BuildContext context) async {
    // Same guard as the mission sheet: a double tap must not complete twice
    // or pop twice.
    if (_submitting) return;
    haptic(context, HapticKind.accept);
    setState(() => _submitting = true);
    final provider = context.read<BoredomProvider>();
    await provider.completeMission(MissionOutcome.done);
    provider.restoreMoodMarker();
    if (!mounted) return;
    // A 20-second reflection closes the loop while the memory is fresh,
    // and it reuses the journal instead of adding new state.
    setState(() => _reflecting = true);
  }

  Future<void> _saveReflection(BuildContext context) async {
    final provider = context.read<BoredomProvider>();
    final navigator = Navigator.of(context);
    await provider.writeJournal(_mission!.id, _note.text, _feel);
    if (mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    return AppKit.sheetShell(
      context,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppKit.lg,
          AppKit.md,
          AppKit.lg,
          AppKit.lg,
        ),
        child: _mission == null
            ? _checkin(context, s, pal)
            : (_reflecting ? _reflect(context, s, pal) : _action(s, pal)),
      ),
    );
  }

  Widget _checkin(BuildContext context, AppStrings s, AppPalette pal) {
    final options = <(String, String, Mood, String)>[
      ('😴', s.microCheckinTired, Mood.lazy, s.microCheckinTiredDesc),
      ('⚡', s.microCheckinRestless, Mood.energetic, s.microCheckinRestlessDesc),
      ('🧠', s.microCheckinCurious, Mood.curious, s.microCheckinCuriousDesc),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.microCheckinTitle,
          style: TextStyle(
            color: pal.textPrimary,
            fontSize: AppKit.fsSubtitle,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppKit.md),
        for (final option in options)
          Padding(
            padding: const EdgeInsets.only(bottom: AppKit.sm),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppKit.rMd),
              onTap: () => _pick(context, option.$3),
              child: AppKit.card(
                color: pal.surface,
                padding: const EdgeInsets.all(AppKit.md),
                child: Row(
                  children: [
                    Text(option.$1, style: const TextStyle(fontSize: 26)),
                    const SizedBox(width: AppKit.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            option.$2,
                            style: TextStyle(
                              color: pal.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: AppKit.fsBody,
                            ),
                          ),
                          Text(
                            option.$4,
                            style: TextStyle(
                              color: pal.textSecondary,
                              fontSize: AppKit.fsCaption,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: pal.textSecondary),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _reflect(BuildContext context, AppStrings s, AppPalette pal) {
    final options = <(JournalMood, String)>[
      (JournalMood.great, s.journalMoodGreat),
      (JournalMood.okay, s.journalMoodOkay),
      (JournalMood.meh, s.journalMoodMeh),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(child: Text('🎉', style: TextStyle(fontSize: 40))),
        const SizedBox(height: AppKit.sm),
        Center(
          child: Text(
            s.microReflectTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: AppKit.fsSubtitle,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: AppKit.md),
        Wrap(
          spacing: AppKit.sm,
          children: [
            for (final option in options)
              ChoiceChip(
                label: Text(option.$2),
                selected: _feel == option.$1,
                onSelected: (_) => setState(() => _feel = option.$1),
              ),
          ],
        ),
        const SizedBox(height: AppKit.md),
        TextField(
          controller: _note,
          maxLength: 140,
          decoration: InputDecoration(
            hintText: s.microReflectHint,
            counterText: '',
            isDense: true,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: AppKit.lg),
        AppKit.primaryButton(
          context: context,
          label: s.dialogSave,
          onPressed: () => _saveReflection(context),
        ),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.microSkipReflect),
          ),
        ),
      ],
    );
  }

  Widget _action(AppStrings s, AppPalette pal) {
    final mission = _mission!;
    final timeUp = _started && _secondsLeft == 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(mission.emoji, style: const TextStyle(fontSize: 44)),
        ),
        const SizedBox(height: AppKit.sm),
        Center(
          child: Text(
            localizedTitle(
              en: mission.title,
              id: mission.titleId,
              code: s.code,
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: AppKit.fsSubtitle,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: AppKit.xs),
        Center(
          child: Text(
            localizedTitle(
              en: mission.description,
              id: mission.descriptionId,
              code: s.code,
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsBody,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: AppKit.md),
        Center(
          child: Text(
            '${s.minutesShort(mission.maxTime.minutes)}  |  ${mission.difficultyStars}',
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsCaption,
            ),
          ),
        ),
        const SizedBox(height: AppKit.lg),
        Center(
          child: Text(
            AppKit.countdownLabel(Duration(seconds: _secondsLeft)),
            style: TextStyle(
              color: timeUp ? pal.warning : pal.textPrimary,
              fontSize: 40,
              fontWeight: FontWeight.bold,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (timeUp)
          Center(
            child: Text(
              s.microTimeUp,
              textAlign: TextAlign.center,
              style: TextStyle(color: pal.warning, fontSize: AppKit.fsCaption),
            ),
          ),
        const SizedBox(height: AppKit.lg),
        if (!_started)
          SizedBox(
            width: double.infinity,
            child: AppKit.outlineButton(
              context: context,
              label: s.microStart,
              onPressed: () async {
                _startTimer();
              },
            ),
          ),
        if (!_started) const SizedBox(height: AppKit.sm),
        SizedBox(
          width: double.infinity,
          child: AppKit.primaryButton(
            context: context,
            label: s.microDone,
            loading: _submitting,
            onPressed: () => _finish(context),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: () => _reroll(context),
            child: Text(s.microReroll),
          ),
        ),
      ],
    );
  }
}
