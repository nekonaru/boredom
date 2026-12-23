import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/app_navigator.dart';
import '../services/day_clock.dart';
import '../services/internal_router.dart';
import 'home_screen.dart';
import 'history_screen.dart';
import 'stats_screen.dart';
import 'achievements_screen.dart';
import 'collection_screen.dart';
import 'profile_screen.dart';
import '../widgets/kit.dart';
import '../widgets/lazy_indexed_stack.dart';
import '../widgets/nav_dock.dart';

/// Bottom-nav shell. Tab switches cross-fade so the change feels smooth
/// instead of an instant swap. A sixth Collection tab is optional and can be
/// turned on in Profile. Internal links switch tabs without any OS URL scheme.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> with RestorationMixin {
  int _index = 0;
  bool _forward = true;

  /// Survives Android process death, so the app reopens on the same tab.
  late final RestorableInt _restoredIndex = RestorableInt(0);

  @override
  String? get restorationId => 'root_shell';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_restoredIndex, 'tab_index');
    _index = _restoredIndex.value;
  }

  void _setIndex(int value) {
    _index = value;
    _restoredIndex.value = value;
  }

  @override
  void initState() {
    super.initState();
    // The shell is always mounted, unlike Home, which may never be built
    // after a restore onto another tab. One listener here keeps the day
    // rollover working from any tab.
    DayClock.instance.addListener(_onDayChange);
    AppNavigator.link.addListener(_onLink);
    // A notification tap on a cold start can publish a link before this
    // shell exists. Apply it once the first frame is ready.
    if (AppNavigator.link.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onLink();
      });
    }
  }

  @override
  void dispose() {
    DayClock.instance.removeListener(_onDayChange);
    AppNavigator.link.removeListener(_onLink);
    super.dispose();
  }

  void _onDayChange() {
    if (mounted) context.read<BoredomProvider>().refreshIfDayChanged();
  }

  void _onLink() {
    final link = AppNavigator.link.value;
    if (link == null || !mounted) return;
    // One-shot: clear before applying so the same target can be opened
    // again later and a stale link never replays on rebuild.
    AppNavigator.link.value = null;
    final provider = context.read<BoredomProvider>();
    final collection = provider.showCollectionTab;
    final profileIndex = collection ? 5 : 4;
    int? target;
    switch (link.route) {
      case AppRoute.home:
        target = 0;
      case AppRoute.missions:
        target = 1;
      case AppRoute.stats:
        target = 2;
      case AppRoute.achievements:
        target = 3;
      case AppRoute.collection:
        if (collection) target = 4;
      case AppRoute.profile:
        target = profileIndex;
    }
    if (target == null) return;
    final destination = target;
    if (destination == 1) {
      provider.applyHistoryArgument(link.argument);
    }
    setState(() {
      _forward = destination > _index;
      _setIndex(destination);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final collection = context.select<BoredomProvider, bool>(
      (p) => p.showCollectionTab,
    );
    final screens = <WidgetBuilder>[
      (_) => const HomeScreen(),
      (_) => const HistoryScreen(),
      (_) => const StatsScreen(),
      (_) => const AchievementsScreen(),
      if (collection) (_) => const CollectionScreen(),
      (_) => const ProfileScreen(),
    ];
    final index = _index.clamp(0, screens.length - 1);
    final pal = context.palette;
    // Opaque, pre-blended wash: a semi-transparent gradient stop rendered
    // stronger than its alpha on some backends, and this keeps the tint
    // exactly 5 percent in every theme.
    final wash = Color.alphaBlend(
      pal.accent.withValues(alpha: 0.05),
      pal.background,
    );
    return Scaffold(
      body: DecoratedBox(
        // A barely-there wash of the accent at the top: the page reads as
        // lit paper instead of a flat fill, without a glow on any element.
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.4,
            colors: [wash, pal.background],
          ),
        ),
        child: _TabTransition(
          index: index,
          forward: _forward,
          // The key resets the stack only when the destination list itself
          // changes (the optional Collection tab), never on a normal switch.
          child: LazyIndexedStack(
            key: ValueKey<int>(screens.length),
            index: index,
            builders: screens,
          ),
        ),
      ),
      bottomNavigationBar: AppNavDock(
        selectedIndex: index,
        onSelected: (i) {
          // A short selection click makes tab changes feel native, and it
          // honours the haptics setting like every other pulse.
          if (_index != i && context.read<BoredomProvider>().hapticsEnabled) {
            HapticFeedback.selectionClick();
          }
          setState(() {
            _forward = i > _index;
            _setIndex(i);
          });
        },
        items: [
          NavDockItem(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            label: s.navHome,
          ),
          NavDockItem(
            icon: Icons.history_outlined,
            selectedIcon: Icons.history_rounded,
            label: s.navMissions,
          ),
          NavDockItem(
            icon: Icons.bar_chart_outlined,
            selectedIcon: Icons.bar_chart_rounded,
            label: s.navStats,
          ),
          NavDockItem(
            icon: Icons.emoji_events_outlined,
            selectedIcon: Icons.emoji_events_rounded,
            label: s.navAchievements,
          ),
          if (collection)
            NavDockItem(
              icon: Icons.collections_bookmark_outlined,
              selectedIcon: Icons.collections_bookmark_rounded,
              label: s.navCollection,
            ),
          NavDockItem(
            icon: Icons.person_outline,
            selectedIcon: Icons.person_rounded,
            label: s.navProfile,
          ),
        ],
      ),
    );
  }
}

/// Directional fade for tab switches that keeps every tab alive.
///
/// The previous build wrapped the whole stack in an AnimatedSwitcher with a
/// changing key, which remounted every screen on each switch and threw away
/// scroll offsets and other state. This animates the stable stack instead:
/// the incoming tab fades in and slides from the side it came from.
class _TabTransition extends StatefulWidget {
  final int index;
  final bool forward;
  final Widget child;

  const _TabTransition({
    required this.index,
    required this.forward,
    required this.child,
  });

  @override
  State<_TabTransition> createState() => _TabTransitionState();
}

class _TabTransitionState extends State<_TabTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppKit.motionNormal,
    value: 1,
  );
  late final Animation<double> _curved = CurvedAnimation(
    parent: _controller,
    curve: AppKit.easeOut,
  );
  double _direction = 1;

  @override
  void didUpdateWidget(covariant _TabTransition old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      _direction = widget.forward ? 1 : -1;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.motionReduced) return widget.child;
    return FadeTransition(
      opacity: _curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(_direction * 0.03, 0),
          end: Offset.zero,
        ).animate(_curved),
        child: widget.child,
      ),
    );
  }
}
