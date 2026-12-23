import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:boredom/services/share_card.dart';
import 'package:boredom/utils/app_theme.dart';

/// The share cards are drawn by hand on a canvas, so these tests are the
/// only guard that the layout still produces a real PNG instead of throwing
/// or painting nothing.
void main() {
  const accent = Color(0xFF7C6CFF);

  void expectPng(List<int>? bytes) {
    expect(bytes, isNotNull);
    expect(bytes!.length, greaterThan(1000));
    // PNG signature, so a silently empty or truncated buffer fails here.
    expect(bytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
  }

  testWidgets('mission card renders a PNG in dark mode', (tester) async {
    final bytes = await tester.runAsync(
      () => ShareCard.renderMissionPng(
        emoji: '🎯',
        title: 'Teach in 5 Minutes',
        description:
            'Explain something you know well to someone in under 5 minutes.',
        xp: 30,
        level: 12,
        levelTitle: 'Curious Wanderer',
        accent: accent,
        palette: AppPalette.dark(accent),
      ),
    );
    expectPng(bytes);
  });

  testWidgets('a very long title stays bounded', (tester) async {
    final bytes = await tester.runAsync(
      () => ShareCard.renderMissionPng(
        emoji: '🧪',
        title: List.filled(6, 'A very long mission title that wraps').join(' '),
        description: List.filled(8, 'A long description line.').join(' '),
        xp: 120,
        level: 40,
        levelTitle: 'Some Very Long Rank Title',
        accent: accent,
        palette: AppPalette.black(accent),
      ),
    );
    expectPng(bytes);
  });

  testWidgets('monthly card renders a PNG in light mode', (tester) async {
    final bytes = await tester.runAsync(
      () => ShareCard.renderMonthlyPng(
        missions: 42,
        xp: 1200,
        streak: 7,
        topCategory: 'Learning',
        code: 'id',
        accent: accent,
        palette: AppPalette.light(accent),
      ),
    );
    expectPng(bytes);
  });
}
