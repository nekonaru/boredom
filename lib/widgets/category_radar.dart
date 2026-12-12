import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/mission.dart';
import '../providers/theme_provider.dart';
import 'kit.dart';

/// Radar view of the strongest categories. Pure math lives in
/// [CategoryRadar.valuesFor] so the drawing can stay dumb and testable.
class CategoryRadar extends StatelessWidget {
  final Map<String, int> counts;

  const CategoryRadar({super.key, required this.counts});

  /// Up to [axes] normalized values, strongest first, padded with zeros.
  /// The largest value becomes 1.0 so the shape compares categories to each
  /// other rather than to an arbitrary goal.
  static List<double> valuesFor(Map<String, int> counts, {int axes = 6}) {
    final sorted = counts.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(axes).toList();
    final max = top.isEmpty ? 0 : top.first.value;
    return List<double>.generate(
      axes,
      (i) => i < top.length && max > 0 ? top[i].value / max : 0.0,
    );
  }

  /// Category labels matching [valuesFor], padded with empty strings.
  static List<String> labelsFor(Map<String, int> counts, {int axes = 6}) {
    final sorted = counts.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(axes).map((e) => e.key).toList();
    return List<String>.generate(axes, (i) => i < top.length ? top[i] : '');
  }

  /// Stored keys are enum names, so the display name follows the language
  /// instead of leaking raw identifiers into the chart or the semantics.
  static String displayLabel(String key, String code) {
    for (final category in MissionCategory.values) {
      if (category.name == key) return category.labelFor(code);
    }
    return key;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final values = valuesFor(counts);
    if (values.every((v) => v == 0)) return const SizedBox.shrink();
    // A painter is invisible to screen readers, so the shape is also stated
    // as text with the real counts.
    final sorted = counts.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final summary = sorted
        .take(6)
        .map((e) => '${displayLabel(e.key, s.code)} ${e.value}')
        .join(', ');
    return Semantics(
      label: '${s.radarTitle}: $summary',
      child: AppKit.card(
        color: pal.surface,
        padding: const EdgeInsets.all(AppKit.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.radarTitle,
              style: TextStyle(
                color: pal.textPrimary,
                fontSize: AppKit.fsSubtitle,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              s.radarDesc,
              style: TextStyle(
                color: pal.textSecondary,
                fontSize: AppKit.fsCaption,
              ),
            ),
            const SizedBox(height: AppKit.md),
            SizedBox(
              height: 220,
              width: double.infinity,
              child: CustomPaint(
                painter: _RadarPainter(
                  values: values,
                  labels: labelsFor(counts)
                      .map((l) => l.isEmpty ? l : displayLabel(l, s.code))
                      .toList(),
                  accent: pal.accent,
                  grid: pal.emptyBar,
                  text: pal.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final Color accent;
  final Color grid;
  final Color text;

  _RadarPainter({
    required this.values,
    required this.labels,
    required this.accent,
    required this.grid,
    required this.text,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final n = values.length;
    if (n < 3) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 26;
    if (radius <= 0) return;

    Offset point(int i, double r) {
      final angle = -math.pi / 2 + 2 * math.pi * i / n;
      return center + Offset(math.cos(angle) * r, math.sin(angle) * r);
    }

    // Rings.
    final gridPaint = Paint()
      ..color = grid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final ring in const [0.33, 0.66, 1.0]) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = point(i, radius * ring);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }
    // Spokes.
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, point(i, radius), gridPaint);
    }

    // Shape.
    final shape = Path();
    for (var i = 0; i < n; i++) {
      final p = point(i, radius * values[i].clamp(0.0, 1.0));
      if (i == 0) {
        shape.moveTo(p.dx, p.dy);
      } else {
        shape.lineTo(p.dx, p.dy);
      }
    }
    shape.close();
    canvas.drawPath(
      shape,
      Paint()
        ..color = accent.withValues(alpha: 0.25)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      shape,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Labels, clipped to a short length so a long category name cannot
    // overflow the canvas.
    for (var i = 0; i < n; i++) {
      if (labels[i].isEmpty) continue;
      final p = point(i, radius + 14);
      final short = labels[i].length > 10
          ? '${labels[i].substring(0, 9)}.'
          : labels[i];
      final painter = TextPainter(
        text: TextSpan(
          text: short,
          style: TextStyle(color: text, fontSize: 9),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, p - Offset(painter.width / 2, painter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) {
    if (old.accent != accent || old.grid != grid || old.text != text) {
      return true;
    }
    if (old.values.length != values.length) return true;
    for (var i = 0; i < values.length; i++) {
      if (old.values[i] != values[i] || old.labels[i] != labels[i]) return true;
    }
    return false;
  }
}
