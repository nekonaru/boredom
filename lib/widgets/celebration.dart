import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../providers/theme_provider.dart';
import '../utils/app_theme.dart';
import 'kit.dart';

/// One queued celebration, with everything resolved at call time so the
/// overlay does not depend on a context that may be gone by the time it runs.
class _PendingCelebration {
  final OverlayState overlay;
  final String emoji;
  final String title;
  final String? subtitle;
  final Color? accent;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;

  const _PendingCelebration({
    required this.overlay,
    required this.emoji,
    required this.title,
    this.subtitle,
    this.accent,
    this.actionLabel,
    this.onAction,
    required this.duration,
  });
}

final List<_PendingCelebration> _celebrationQueue = [];
bool _celebrationShowing = false;

/// Shows a brief celebratory overlay: a confetti burst behind a card that
/// pops in, lingers, and fades out. Used for mission completion and
/// achievement unlocks so a win feels like a win instead of a plain
/// snackbar. Safe to call from a button handler; the overlay sits above
/// every route (including modal sheets) and dismisses itself.
///
/// Calls are queued, so an XP celebration followed by a level-up shows one
/// after the other instead of two cards and two confetti bursts stacked.
void showCelebration(
  BuildContext context, {
  required String emoji,
  required String title,
  String? subtitle,
  Color? accent,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(milliseconds: 2600),
}) {
  _celebrationQueue.add(
    _PendingCelebration(
      overlay: Overlay.of(context, rootOverlay: true),
      emoji: emoji,
      title: title,
      subtitle: subtitle,
      accent: accent,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    ),
  );
  _showNextCelebration();
}

/// Test only: a disposed overlay can leave the queue stuck between widget
/// tests, so tests clear it explicitly.
@visibleForTesting
void resetCelebrationsForTest() {
  _celebrationQueue.clear();
  _celebrationShowing = false;
}

void _showNextCelebration() {
  if (_celebrationShowing || _celebrationQueue.isEmpty) return;
  // A queued overlay can be gone by the time its turn comes (for example an
  // app teardown between two celebrations), so drop dead entries.
  while (_celebrationQueue.isNotEmpty &&
      !_celebrationQueue.first.overlay.mounted) {
    _celebrationQueue.removeAt(0);
  }
  if (_celebrationQueue.isEmpty) return;
  _celebrationShowing = true;
  final next = _celebrationQueue.removeAt(0);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _CelebrationOverlay(
      emoji: next.emoji,
      title: next.title,
      subtitle: next.subtitle,
      accent: next.accent,
      actionLabel: next.actionLabel,
      onAction: next.onAction,
      duration: next.duration,
      // Exactly one of these runs per overlay: completion or teardown.
      onDismissed: () {
        entry.remove();
        _celebrationShowing = false;
        _showNextCelebration();
      },
      onAbandoned: () {
        _celebrationShowing = false;
        _showNextCelebration();
      },
    ),
  );
  next.overlay.insert(entry);
}

/// One confetti piece. Parameters are fixed at construction so the burst
/// is deterministic across frames (no flicker from a shared Random).
class _Particle {
  final double angle;
  final double speed;
  final double size;
  final double spin;
  final Color color;

  const _Particle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.spin,
    required this.color,
  });
}

List<_Particle> _buildParticles(Color accent) {
  const palette = <Color>[
    Color(0xFFFFC94D), // gold
    Color(0xFFFF6B6B), // red
    Color(0xFF4DD6A8), // green
    Color(0xFF6BB8FF), // blue
    Color(0xFFB48CFF), // purple
  ];
  const count = 68;
  final rand = math.Random(42);
  return List.generate(count, (i) {
    final angle = (i / count) * 2 * math.pi + rand.nextDouble() * 0.5;
    return _Particle(
      angle: angle,
      speed: 0.45 + rand.nextDouble() * 0.6,
      size: 4 + rand.nextDouble() * 4,
      spin: rand.nextDouble() * 2 - 1,
      color: i % 3 == 0 ? accent : palette[i % palette.length],
    );
  });
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_Particle> particles;

  _ConfettiPainter({required this.progress, required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final origin = Offset(size.width / 2, size.height * 0.40);
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    for (final p in particles) {
      final travel = progress * p.speed;
      final dx = math.cos(p.angle) * travel * size.width * 0.62;
      final dy =
          math.sin(p.angle) * travel * size.height * 0.62 +
          travel * travel * size.height * 0.9;
      final pos = origin + Offset(dx, dy);
      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * progress * 6);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: p.size * 2,
          height: p.size * 1.4,
        ),
        const Radius.circular(2),
      );
      canvas.drawRRect(rect, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) =>
      old.progress != progress || old.particles != particles;
}

class _CelebrationOverlay extends StatefulWidget {
  final String emoji;
  final String title;
  final String? subtitle;
  final Color? accent;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final VoidCallback onDismissed;

  /// Runs when the overlay is torn down without finishing, so the queue
  /// cannot stay stuck forever.
  final VoidCallback onAbandoned;

  const _CelebrationOverlay({
    required this.emoji,
    required this.title,
    this.subtitle,
    this.accent,
    this.actionLabel,
    this.onAction,
    required this.duration,
    required this.onDismissed,
    required this.onAbandoned,
  });

  @override
  State<_CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<_CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _cardScale;
  late final Animation<double> _cardOpacity;
  late final List<_Particle> _particles;
  bool _started = false;
  bool _finished = false;

  /// Single exit path. The action button and the animation completion can
  /// race, and removal must happen exactly once.
  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onDismissed();
  }

  @override
  void initState() {
    super.initState();
    _particles = _buildParticles(widget.accent ?? const Color(0xFFFFC94D));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The motion duration reads MediaQuery, which is not allowed in
    // initState. didChangeDependencies runs once before the first build.
    if (_started) return;
    _started = true;
    _controller = AnimationController(
      vsync: this,
      duration: AppKit.motion(context, widget.duration),
    );
    _cardScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack),
    );
    _cardOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.12, curve: Curves.easeOut),
    );
    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
  }

  @override
  void dispose() {
    if (!_finished) widget.onAbandoned();
    if (_started) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final accent = widget.accent ?? pal.accent;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          // Confetti resolves within the first 60% so it reads as a burst,
          // not slow-motion rain.
          final confetti = (t / 0.6).clamp(0.0, 1.0);
          // Whole overlay fades out over the last 15%.
          final fade = t < 0.85 ? 1.0 : (1.0 - (t - 0.85) / 0.15);
          return Stack(
            children: [
              Opacity(
                opacity: 0.35 * fade,
                child: const ColoredBox(color: Colors.black),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _ConfettiPainter(
                    progress: confetti,
                    particles: _particles,
                  ),
                ),
              ),
              Center(
                child: Opacity(
                  opacity: _cardOpacity.value * fade,
                  child: Transform.scale(
                    scale: _cardScale.value,
                    child: _card(accent, pal),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _card(Color accent, AppPalette pal) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 36),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      constraints: const BoxConstraints(maxWidth: 340),
      decoration: BoxDecoration(
        color: pal.surfaceElevated,
        borderRadius: BorderRadius.circular(AppKit.rHero),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.25),
            blurRadius: 48,
            spreadRadius: -12,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decorative: the title and subtitle are the announcement.
          ExcludeSemantics(
            child: Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.14),
              ),
              child: Text(widget.emoji, style: const TextStyle(fontSize: 36)),
            ),
          ),
          const SizedBox(height: AppKit.lg),
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: AppKit.displayStyle(
              context,
              size: AppKit.fsTitle,
              height: 1.2,
              letterSpacing: -0.3,
            ),
          ),
          if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
            const SizedBox(height: AppKit.sm),
            Text(
              widget.subtitle!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: pal.textSecondary,
                fontSize: AppKit.fsBody,
                height: 1.4,
              ),
            ),
          ],
          if (widget.actionLabel != null && widget.onAction != null) ...[
            const SizedBox(height: 4),
            TextButton(
              onPressed: () {
                widget.onAction?.call();
                _finish();
              },
              style: TextButton.styleFrom(
                foregroundColor: accent,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              child: Text(widget.actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
