import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/achievement.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/achievement_catalog.dart';
import '../widgets/accessible.dart';
import '../widgets/achievement_badge.dart';
import '../widgets/achievement_filters.dart';
import '../widgets/kit.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  String _filter = 'all';
  String _query = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    // Provider publishes a stable cached Set, so this only rebuilds when
    // the unlocked set actually changes.
    final unlockedIds = context.select<BoredomProvider, Set<String>>(
      (p) => p.unlockedAchievementIds,
    );
    final pinnedIds = context.select<BoredomProvider, Set<String>>(
      (p) => p.pinnedAchievements,
    );
    final progress = context.select<BoredomProvider, UserProgress>(
      (p) => p.progress,
    );
    final actions = context.read<BoredomProvider>();
    // Pinned and unlocked achievements lead the grid; the rest keep catalog
    // order. Recomputed per build from a stable catalog and stable id sets.
    const all = AchievementCatalog.all;
    final query = _query.trim().toLowerCase();
    final visible = all.where((a) {
      final unlocked = unlockedIds.contains(a.id);
      final stateOk =
          _filter == 'all' ||
          (_filter == 'unlocked' && unlocked) ||
          (_filter == 'locked' && !unlocked);
      if (!stateOk) return false;
      if (query.isEmpty) return true;
      final title = s.code == 'id' ? (a.titleId ?? a.title) : a.title;
      return title.toLowerCase().contains(query) ||
          a.description.toLowerCase().contains(query);
    }).toList();
    final ordered = <Achievement>[
      ...visible.where((a) => pinnedIds.contains(a.id)),
      ...visible.where((a) => !pinnedIds.contains(a.id)),
    ];
    final unlockedCount = all.where((a) => unlockedIds.contains(a.id)).length;

    return SafeArea(
      child: AppKit.contentWidth(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppKit.lg,
                AppKit.md,
                AppKit.lg,
                0,
              ),
              sliver: SliverList.list(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          s.achievementsTitle,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: pal.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppKit.sm,
                          vertical: AppKit.xs,
                        ),
                        decoration: BoxDecoration(
                          color: pal.accent.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$unlockedCount/${all.length}',
                          style: TextStyle(
                            color: pal.accentText,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppKit.md),
                  AchievementFilters(
                    unlockedIds: unlockedIds,
                    achievements: AchievementCatalog.all,
                    labelAll: s.achievementFilterAll,
                    labelUnlocked: s.achievementFilterUnlocked,
                    labelLocked: s.achievementFilterLocked,
                    selectedFilter: _filter,
                    onFilterChanged: (value) => setState(() => _filter = value),
                  ),
                  const SizedBox(height: AppKit.sm),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    style: TextStyle(color: pal.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: s.achievementSearchHint,
                      hintStyle: TextStyle(
                        color: pal.textSecondary,
                        fontSize: 13,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        size: 18,
                        color: pal.textSecondary,
                      ),
                      isDense: true,
                      filled: true,
                      fillColor: pal.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppKit.rMd),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppKit.lg),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppKit.lg),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppKit.md,
                  mainAxisSpacing: AppKit.md,
                  childAspectRatio: 0.9,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final a = ordered[index];
                  final unlocked = unlockedIds.contains(a.id);
                  final pinned = pinnedIds.contains(a.id);
                  // A locked badge keeps the plain, non-interactive card.
                  // Only unlocked badges expose the pin button.
                  return Stack(
                    children: [
                      AchievementBadge(achievement: a, unlocked: unlocked),
                      if (unlocked)
                        Positioned(
                          top: AppKit.xs,
                          right: AppKit.xs / 2,
                          child: AccessibleIconButton(
                            icon: pinned
                                ? Icons.push_pin
                                : Icons.push_pin_outlined,
                            color: pinned ? pal.accent : pal.textSecondary,
                            tooltip: pinned
                                ? s.unpinAchievementNamed(a.title)
                                : s.pinAchievementNamed(a.title),
                            onPressed: () => actions.togglePinned(a.id),
                          ),
                        ),
                    ],
                  );
                }, childCount: ordered.length),
              ),
            ),
            if (ordered.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppKit.lg),
                sliver: SliverToBoxAdapter(
                  child: AppKit.emptyState(
                    context,
                    emoji: '🔍',
                    title: s.searchEmpty,
                    subtitle: '',
                    actionLabel: s.clearFilters,
                    onAction: () => setState(() {
                      _searchController.clear();
                      _query = '';
                      _filter = 'all';
                    }),
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppKit.lg,
                AppKit.xxl,
                AppKit.lg,
                0,
              ),
              sliver: SliverList.list(
                children: [
                  Text(
                    s.progressTitle,
                    style: TextStyle(
                      color: pal.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppKit.md),
                  ...all.where((a) => a.metric != AchievementMetric.special).map((
                    a,
                  ) {
                    final current = actions.achievementProgress(
                      a,
                      missions: progress.totalMissionsCompleted,
                      level: progress.level,
                    );
                    final ratio = a.target == 0
                        ? 0.0
                        : (current / a.target).clamp(0.0, 1.0);
                    final unlocked = unlockedIds.contains(a.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppKit.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${a.emoji} ${localizedTitle(en: a.title, id: a.titleId, code: s.code)}',
                                style: TextStyle(
                                  color: pal.textPrimary,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                '$current/${a.target}',
                                style: TextStyle(
                                  color: pal.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppKit.xs),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppKit.rSm),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: AppKit.md,
                              backgroundColor: pal.emptyBar,
                              valueColor: AlwaysStoppedAnimation(
                                unlocked ? pal.success : pal.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: AppKit.xxl)),
          ],
        ),
      ),
    );
  }
}
