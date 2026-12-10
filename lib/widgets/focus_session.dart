import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/mission.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/feedback.dart';
import 'accessible.dart';
import 'kit.dart';
import 'mission_steps.dart';

/// Full-screen focus timer for the active mission. Returns the outcome when
/// the mission was completed, or null when it was dismissed.
Future<MissionOutcome?> showFocusSession(BuildContext context) {
  return Navigator.of(context).push<MissionOutcome>(
    PageRouteBuilder(
      transitionDuration: AppKit.motion(context, AppKit.motionNormal),
      pageBuilder: (_, _, _) => const FocusSession(),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

/// One mission, one timer, nothing else on screen. The mission sheet stays
/// underneath, so finishing here closes both through the normal guards.
class FocusSession extends StatefulWidget {
  const FocusSession({super.key});

  @override
  State<FocusSession> createState() => _FocusSessionState();
}

class _FocusSessionState extends State<FocusSession> {
  Timer? _timer;
  int _total = 0;
  int _secondsLeft = 0;
  bool _running = false;
  bool _submitting = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final mission = context.read<BoredomProvider>().currentMission?.mission;
    _total = (mission?.maxTime.minutes ?? 5) * 60;
    _secondsLeft = _total;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    haptic(context, HapticKind.tap);
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_secondsLeft > 0) _secondsLeft--;
        if (_secondsLeft == 0) {
          _running = false;
          timer.cancel();
        }
      });
    });
  }

  Future<void> _finish() async {
    if (_submitting) return;
    haptic(context, HapticKind.accept);
    setState(() => _submitting = true);
    final provider = context.read<BoredomProvider>();
    final navigator = Navigator.of(context);
    await provider.completeMission(MissionOutcome.done);
    provider.restoreMoodMarker();
    if (mounted) navigator.pop(MissionOutcome.done);
  }

  void _skip() {
    context.read<BoredomProvider>().dismissMission();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final instance = context.select<BoredomProvider, MissionInstance?>(
      (p) => p.currentMission,
    );
    final provider = context.read<BoredomProvider>();
    final mission = instance?.mission;
    final progress = _total == 0 ? 0.0 : 1 - (_secondsLeft / _total);
    final done = _secondsLeft == 0;

    return Scaffold(
      backgroundColor: pal.background,
      body: SafeArea(
        child: AppKit.contentWidth(
          child: Padding(
            padding: const EdgeInsets.all(AppKit.lg),
            child: Column(
              children: [
                Row(
                  children: [
                    AccessibleIconButton(
                      icon: Icons.close,
                      color: pal.textSecondary,
                      tooltip: s.focusBack,
                      onPressed: _skip,
                    ),
                    const Spacer(),
                    Text(
                      s.focusTitle,
                      style: TextStyle(
                        color: pal.textSecondary,
                        fontSize: AppKit.fsCaption,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 44),
                  ],
                ),
                // Scrollable middle: a short viewport (landscape, split
                // screen, big text scale) must never overflow the buttons
                // away.
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: AppKit.lg),
                        if (mission != null) ...[
                          Text(
                            mission.emoji,
                            style: const TextStyle(fontSize: 56),
                          ),
                          const SizedBox(height: AppKit.md),
                          Text(
                            localizedTitle(
                              en: mission.title,
                              id: mission.titleId,
                              code: s.code,
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: pal.textPrimary,
                              fontSize: AppKit.fsTitle,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppKit.xs),
                          Text(
                            localizedTitle(
                              en: mission.description,
                              id: mission.descriptionId,
                              code: s.code,
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: pal.textSecondary,
                              fontSize: AppKit.fsBody,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: AppKit.xxl),
                          SizedBox(
                            width: 220,
                            height: 220,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox.expand(
                                  child: CircularProgressIndicator(
                                    value: progress.clamp(0.0, 1.0),
                                    strokeWidth: 10,
                                    backgroundColor: pal.emptyBar,
                                    valueColor: AlwaysStoppedAnimation(
                                      done ? pal.success : pal.accent,
                                    ),
                                  ),
                                ),
                                Text(
                                  AppKit.countdownLabel(
                                    Duration(seconds: _secondsLeft),
                                  ),
                                  style: TextStyle(
                                    color: pal.textPrimary,
                                    fontSize: 44,
                                    fontWeight: FontWeight.bold,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (done) ...[
                            const SizedBox(height: AppKit.md),
                            Text(
                              s.microTimeUp,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: pal.warning,
                                fontSize: AppKit.fsCaption,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppKit.xl),
                          // The same step checklist as the mission sheet, so
                          // focus mode is a complete working surface, not a
                          // timer bolted next to one.
                          MissionSteps(provider: provider, s: s, pal: pal),
                        ],
                        const SizedBox(height: AppKit.lg),
                      ],
                    ),
                  ),
                ),
                if (!done)
                  AppKit.outlineButton(
                    context: context,
                    label: _running
                        ? s.focusPause
                        : (_secondsLeft == _total
                              ? s.focusStart
                              : s.focusResume),
                    onPressed: () async => _toggle(),
                  ),
                const SizedBox(height: AppKit.sm),
                AppKit.primaryButton(
                  context: context,
                  label: s.focusDone,
                  loading: _submitting,
                  onPressed: () => _finish(),
                ),
                Center(
                  child: TextButton(onPressed: _skip, child: Text(s.skipBtn)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
