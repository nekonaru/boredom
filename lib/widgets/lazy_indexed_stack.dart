import 'package:flutter/widgets.dart';

/// Shows one slot at a time from a list of factory closures.
///
/// A builder runs only the first time its index is visited. The resulting
/// widget is cached and reused, so state such as scroll offsets survives tab
/// switches. Slots that were never visited render an empty box.
class LazyIndexedStack extends StatefulWidget {
  const LazyIndexedStack({
    super.key,
    required this.index,
    required this.builders,
  });

  /// The slot to display. Values outside the builder range are clamped.
  final int index;

  /// One factory per slot. Each factory runs at most once.
  final List<WidgetBuilder> builders;

  @override
  State<LazyIndexedStack> createState() => _LazyIndexedStackState();
}

class _LazyIndexedStackState extends State<LazyIndexedStack> {
  final Map<int, Widget> _built = <int, Widget>{};

  @override
  Widget build(BuildContext context) {
    final builders = widget.builders;
    final int index = builders.isEmpty
        ? 0
        : widget.index.clamp(0, builders.length - 1).toInt();
    final children = List<Widget>.generate(builders.length, (i) {
      final cached = _built[i];
      if (cached != null) return cached;
      if (i != index) return const SizedBox.shrink();
      final built = builders[i](context);
      _built[i] = built;
      return built;
    });
    return IndexedStack(index: index, children: children);
  }
}
