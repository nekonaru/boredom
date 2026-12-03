import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boredom/providers/theme_provider.dart';
import 'package:boredom/widgets/kit.dart';

/// Guards the motion unification: animation durations resolve through
/// AppKit.motion, so reduced motion gets AppKit.motionFast instead of the
/// authored duration.
///
/// The audit looks for a raw const Duration(milliseconds: ...) literal on an
/// animation duration argument. Timers, debounces and other non-animation
/// durations are out of scope.
///
/// The allowlist is deliberately small. kit.dart defines the motion tokens
/// and app_theme.dart holds theme timing, so neither file is scanned. A
/// literal already passed to AppKit.motion is allowed, including when the
/// call wraps onto the next line. No other file or pattern is exempt.
void main() {
  const skipFiles = <String>{'kit.dart', 'app_theme.dart'};
  final literal = RegExp(r'const Duration\(milliseconds:');
  final animationArg = RegExp(
    r'\b(?:animationDuration|duration|reverseDuration|switchInDuration|'
    r'switchOutDuration)\s*:',
  );

  test('no raw animation duration literals outside AppKit.motion', () {
    final offenders = <String>[];
    final root = Directory('lib');
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final name = entity.uri.pathSegments.last;
      if (skipFiles.contains(name)) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (!literal.hasMatch(lines[i])) continue;
        if (!animationArg.hasMatch(lines[i])) continue;
        // AppKit.motion may open on one of the two previous lines.
        final start = i < 2 ? 0 : i - 2;
        final window = lines.sublist(start, i + 1).join('\n');
        if (window.contains('AppKit.motion')) continue;
        offenders.add('$name:${i + 1}: ${lines[i].trim()}');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'Route these through AppKit.motion: ${offenders.join(', ')}',
    );
  });

  testWidgets('AppKit.motion returns motionFast when reduceMotion is on',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final theme = ThemeProvider.instance;
    final previous = theme.reduceMotion;
    addTearDown(() {
      theme.reduceMotion = previous;
    });
    await theme.setReduceMotion(true);

    Duration? resolved;
    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeProvider>.value(
        value: theme,
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              resolved = AppKit.motion(
                context,
                const Duration(milliseconds: 2600),
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    expect(resolved, AppKit.motionFast);
  });
}
