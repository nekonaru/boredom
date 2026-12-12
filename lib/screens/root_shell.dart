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
    final pal = context.palette;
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
    return Scaffold(
      body: AppKit.pageDirectionalTransition(
        key: ValueKey<int>(index),
        forward: _forward,
        child: LazyIndexedStack(index: index, builders: screens),
        duration: AppKit.motion(context, const Duration(milliseconds: 240)),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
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
        backgroundColor: pal.surface,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        animationDuration: AppKit.motion(
          context,
          const Duration(milliseconds: 200),
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: s.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: s.navMissions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart),
            label: s.navStats,
          ),
          NavigationDestination(
            icon: const Icon(Icons.emoji_events_outlined),
            selectedIcon: const Icon(Icons.emoji_events),
            label: s.navAchievements,
          ),
          if (collection)
            NavigationDestination(
              icon: const Icon(Icons.collections_bookmark_outlined),
              selectedIcon: const Icon(Icons.collections_bookmark),
              label: s.navCollection,
            ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: s.navProfile,
          ),
        ],
      ),
    );
  }
}
