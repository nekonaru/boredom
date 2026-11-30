import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:boredom/widgets/lazy_indexed_stack.dart';

void main() {
  List<int> freshCounters() => List<int>.filled(3, 0);

  List<WidgetBuilder> buildersFor(List<int> counters) => <WidgetBuilder>[
        (_) {
          counters[0]++;
          return const Text('Page 0');
        },
        (_) {
          counters[1]++;
          return const Text('Page 1');
        },
        (_) {
          counters[2]++;
          return const Text('Page 2');
        },
      ];

  Future<void> pumpAt(
    WidgetTester tester,
    List<WidgetBuilder> builders,
    int index,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LazyIndexedStack(
          key: const Key('lazyStack'),
          index: index,
          builders: builders,
        ),
      ),
    );
  }

  // RenderIndexedStack only visits the displayed child for semantics, so this
  // tells us which slot is actually on screen rather than merely mounted.
  String? displayedPage(WidgetTester tester) {
    final stack = tester.renderObject<RenderIndexedStack>(
      find.byType(IndexedStack),
    );
    final visited = <RenderObject>{};
    stack.visitChildrenForSemantics(visited.add);
    for (var i = 0; i < 3; i++) {
      final finder = find.text('Page $i');
      if (finder.evaluate().isEmpty) continue;
      if (visited.contains(tester.renderObject<RenderBox>(finder))) {
        return 'Page $i';
      }
    }
    return null;
  }

  testWidgets('builds only the visited index and caches each widget',
      (tester) async {
    final counters = freshCounters();
    final builders = buildersFor(counters);

    await pumpAt(tester, builders, 0);

    expect(counters, <int>[1, 0, 0]);
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 0);
    expect(displayedPage(tester), 'Page 0');

    // Jumping to index 2 must not build the skipped index 1.
    await pumpAt(tester, builders, 2);

    expect(counters, <int>[1, 0, 1]);
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 2);
    expect(displayedPage(tester), 'Page 2');

    // Revisiting a built index reuses the cached widget, no rebuild.
    await pumpAt(tester, builders, 0);

    expect(counters, <int>[1, 0, 1]);
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 0);
    expect(displayedPage(tester), 'Page 0');
  });

  testWidgets('clamps an out-of-range index instead of throwing',
      (tester) async {
    final counters = freshCounters();
    final builders = buildersFor(counters);

    await pumpAt(tester, builders, 99);

    expect(counters, <int>[0, 0, 1]);
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 2);
    expect(displayedPage(tester), 'Page 2');

    await pumpAt(tester, builders, -7);

    expect(counters, <int>[1, 0, 1]);
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 0);
    expect(displayedPage(tester), 'Page 0');
  });
}
