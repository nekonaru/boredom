import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/custom_mission.dart';
import '../models/journal_entry.dart';
import '../models/mission.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/history_filter.dart';
import '../services/mission_catalog.dart';
import '../services/csv_export.dart';
import '../services/day_clock.dart';
import '../services/share_card.dart';
import '../services/storage_service.dart';
import '../utils/date_format.dart';
import '../utils/feedback.dart';
import '../widgets/inbox_section.dart';
import '../widgets/accessible.dart';
import '../widgets/journal_sheet.dart';
import '../widgets/kit.dart';
import '../widgets/mission_sheet.dart';
import '../widgets/quest_chain_section.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  int _lastFilterRevision = -1;
  bool _filtersOpen = false;

  @override
  void initState() {
    super.initState();
    DayClock.instance.addListener(_onDayChange);
  }

  @override
  void dispose() {
    DayClock.instance.removeListener(_onDayChange);
    _searchController.dispose();
    super.dispose();
  }

  /// Date windows are computed at build time, so a new day needs a rebuild.
  void _onDayChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final code = s.code;
    final history = context.select<BoredomProvider, List<CompletedMission>>(
      (p) => p.history,
    );
    final favorites = context.select<BoredomProvider, Set<String>>(
      (p) => p.favoriteIds,
    );
    final customMissions = context.select<BoredomProvider, List<CustomMission>>(
      (p) => p.customMissions,
    );
    final actions = context.read<BoredomProvider>();
    final query = context.select<BoredomProvider, String>(
      (p) => p.historyQuery,
    );
    final range = context.select<BoredomProvider, HistoryRange>(
      (p) => p.historyRange,
    );
    final outcome = context.select<BoredomProvider, HistoryFilter>(
      (p) => p.historyOutcome,
    );
    final sort = context.select<BoredomProvider, HistorySort>(
      (p) => p.historySort,
    );
    final revision = context.select<BoredomProvider, int>(
      (p) => p.historyFilterRevision,
    );
    if (revision != _lastFilterRevision) {
      _lastFilterRevision = revision;
      if (_searchController.text != query) {
        _searchController.text = query;
      }
    }
    // O(1) catalog lookup so resolving titles/categories for every history
    // row is O(n) instead of O(n*m) per build (n = rows, m = catalog size).
    final catalogMap = {for (final m in MissionCatalog.all) m.id: m};

    final filtered = HistoryFilters.sort(
      HistoryFilters.apply(
        history,
        query: query,
        range: range,
        outcome: outcome,
        now: DateTime.now(),
        titleOf: (e) => _titleFor(e, catalogMap, code),
        categoryOf: (e) => _categoryFor(e, catalogMap, code),
      ),
      sort,
    );
    final favoriteMissions = MissionCatalog.all
        .where((m) => favorites.contains(m.id))
        .toList();
    // Favorites pointing at missions this build no longer ships. They
    // used to vanish silently while still counting toward the stored set,
    // with no way for the user to see or clear them.
    final orphanFavorites = favorites
        .where((id) => actions.missionById(id) == null)
        .toList();

    return SafeArea(
      // A readable column on tablets, same as Home.
      child: AppKit.contentWidth(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.missionsTitle,
                          style: TextStyle(
                            color: pal.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      AccessibleIconButton(
                        icon: Icons.menu_book_outlined,
                        color: pal.textSecondary,
                        tooltip: s.journalViewAll,
                        onPressed: () => showJournalSheet(context),
                      ),
                      AccessibleIconButton(
                        icon: Icons.file_download_outlined,
                        color: pal.textSecondary,
                        tooltip: s.backupExport,
                        onPressed: () async {
                          final csv = CsvExport.buildCsv(history, code: s.code);
                          await ShareCard.shareText(csv);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const QuestChainSection(),
                  const SizedBox(height: 24),
                  const InboxSection(),
                  const SizedBox(height: 24),
                  AppDisclosure(
                    title: s.customTitle,
                    icon: Icons.edit_note_outlined,
                    children: [
                      Text(
                        s.customDesc,
                        style: TextStyle(
                          color: pal.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _showAddCustomDialog(context, s),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(s.customAdd),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: pal.accent,
                          side: BorderSide(color: pal.accent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (customMissions.where((m) => !m.archived).isEmpty)
                        Text(
                          s.customEmpty,
                          style: TextStyle(
                            color: pal.textSecondary,
                            fontSize: 12,
                          ),
                        )
                      else
                        ...customMissions
                            .where((m) => !m.archived)
                            .map(
                              (m) => _CustomMissionTile(
                                mission: m,
                                onEdit: () => _showEditCustomDialog(
                                  context,
                                  s,
                                  actions,
                                  m,
                                ),
                              ),
                            ),
                      if (customMissions.any((m) => m.archived)) ...[
                        const SizedBox(height: 12),
                        Text(
                          s.archivedTitle,
                          style: TextStyle(
                            color: pal.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...customMissions
                            .where((m) => m.archived)
                            .map(
                              (m) => _CustomMissionTile(
                                mission: m,
                                onEdit: () => _showEditCustomDialog(
                                  context,
                                  s,
                                  actions,
                                  m,
                                ),
                              ),
                            ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                  const SizedBox(height: 24),
                  AppDisclosure(
                    title: s.favoritesTitle,
                    icon: Icons.favorite_border,
                    children: [
                      if (favoriteMissions.isEmpty)
                        Text(
                          s.favoritesEmpty,
                          style: TextStyle(
                            color: pal.textSecondary,
                            fontSize: 12,
                          ),
                        )
                      else
                        ...favoriteMissions.map(
                          (m) => _FavoriteTile(
                            mission: m,
                            code: code,
                            onUnfavorite: () => actions.toggleFavorite(m.id),
                          ),
                        ),
                      if (orphanFavorites.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          s.favoriteOrphans(orphanFavorites.length),
                          style: TextStyle(
                            color: pal.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => actions.pruneOrphanFavorites(),
                          icon: const Icon(
                            Icons.cleaning_services_outlined,
                            size: 16,
                          ),
                          label: Text(s.favoritePruneAction),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    s.historyTitle,
                    style: TextStyle(
                      color: pal.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => actions.setHistoryQuery(v),
                    decoration: InputDecoration(
                      hintText: s.searchHint,
                      hintStyle: TextStyle(
                        color: pal.textSecondary,
                        fontSize: 13,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: pal.textSecondary,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: pal.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    style: TextStyle(color: pal.textPrimary, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  // Filters stay collapsed by default so the list is not pushed
                  // off screen by four rows of chips. The badge counts only the
                  // values that differ from the default view.
                  _FilterDisclosure(
                    open: _filtersOpen,
                    activeCount:
                        (range == HistoryRange.all ? 0 : 1) +
                        (outcome == HistoryFilter.all ? 0 : 1) +
                        (sort == HistorySort.newestFirst ? 0 : 1),
                    title: s.filterTitle,
                    onToggle: () =>
                        setState(() => _filtersOpen = !_filtersOpen),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final r in HistoryRange.values)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(s.historyRangeLabel(r)),
                                    selected: range == r,
                                    onSelected: (_) =>
                                        actions.setHistoryRange(r),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final o in HistoryFilter.values)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(s.outcomeFilterLabel(o)),
                                    selected: outcome == o,
                                    onSelected: (_) =>
                                        actions.setHistoryOutcome(o),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final order in HistorySort.values)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(s.historySortLabel(order)),
                                    selected: sort == order,
                                    onSelected: (_) =>
                                        actions.setHistorySort(order),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => actions.clearHistoryFilters(),
                            icon: const Icon(
                              Icons.filter_alt_off_outlined,
                              size: 16,
                            ),
                            label: Text(s.clearFilters),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Says out loud how many rows are stored versus how many
                  // you have actually completed, so a capped list can never
                  // be mistaken for the whole record.
                  Text(
                    s.historyCount(filtered.length, history.length),
                    style: TextStyle(color: pal.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  if (history.length >= StorageService.kMaxHistoryEntries)
                    Text(
                      s.historyCapNotice(StorageService.kMaxHistoryEntries),
                      style: TextStyle(color: pal.textSecondary, fontSize: 12),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            if (filtered.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverToBoxAdapter(
                  child: AppKit.emptyState(
                    context,
                    emoji:
                        HistoryFilters.isUnfiltered(
                          query: query,
                          range: range,
                          outcome: outcome,
                        )
                        ? '🎲'
                        : '🔍',
                    title:
                        HistoryFilters.isUnfiltered(
                          query: query,
                          range: range,
                          outcome: outcome,
                        )
                        ? s.historyEmptyTitle
                        : s.searchEmpty,
                    subtitle:
                        HistoryFilters.isUnfiltered(
                          query: query,
                          range: range,
                          outcome: outcome,
                        )
                        ? s.historyEmpty
                        : '',
                    actionLabel: s.rollMissionShort,
                    onAction: () async {
                      actions.rollMission();
                      if (context.mounted) await showMissionSheet(context);
                      // The level-up toast belongs to this screen when the
                      // completion happened here; clear it so Home cannot
                      // replay it later.
                      actions.clearLastXpGained();
                      actions.clearLastUnlockedAchievements();
                      actions.clearLastLevelUp();
                    },
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final entry = filtered[index];
                    return _HistoryTile(
                      entry: entry,
                      code: code,
                      catalog: catalogMap,
                      journal: actions.journalFor(entry.missionId),
                      s: s,
                      onReplay: () async {
                        final ok = await actions.replayMission(entry.missionId);
                        if (!ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.replayBlocked)),
                          );
                          return;
                        }
                        if (context.mounted) await showMissionSheet(context);
                      },
                      onJournal: () => _showJournalSheet(context, s, entry),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showJournalSheet(
    BuildContext context,
    AppStrings s,
    CompletedMission entry,
  ) async {
    final pal = context.palette;
    final provider = context.read<BoredomProvider>();
    final existing = provider.journalFor(entry.missionId);
    final controller = TextEditingController(text: existing?.note ?? '');
    var mood = existing?.mood ?? JournalMood.okay;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: StatefulBuilder(
          builder: (sheetContext, setSheetState) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppKit.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.journalTitle,
                    style: TextStyle(
                      color: pal.textPrimary,
                      fontSize: AppKit.fsTitle,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppKit.sm),
                  Text(
                    s.journalHint,
                    style: TextStyle(color: pal.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: AppKit.md),
                  TextField(
                    controller: controller,
                    maxLines: 3,
                    maxLength: 160,
                    style: TextStyle(color: pal.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: pal.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppKit.rMd),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppKit.md),
                  Row(
                    children: [
                      for (final m in JournalMood.values)
                        Padding(
                          padding: const EdgeInsets.only(right: AppKit.sm),
                          child: AppKit.chip(
                            sheetContext,
                            label: switch (m) {
                              JournalMood.great => s.journalMoodGreat,
                              JournalMood.okay => s.journalMoodOkay,
                              JournalMood.meh => s.journalMoodMeh,
                            },
                            selected: mood == m,
                            onTap: () => setSheetState(() => mood = m),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppKit.lg),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: () => Navigator.of(sheetContext).pop(true),
                      child: Text(s.dialogSave),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (saved == true && context.mounted) {
      await provider.writeJournal(entry.missionId, controller.text, mood);
    }
    controller.dispose();
  }

  Future<void> _showAddCustomDialog(BuildContext context, AppStrings s) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    double xp = 30;
    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final pal = context.palette;
          return AlertDialog(
            backgroundColor: pal.surfaceElevated,
            title: Text(
              s.customAdd,
              style: TextStyle(color: pal.textPrimary, fontSize: 17),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      hintText: s.customNameHint,
                      hintStyle: TextStyle(color: pal.textSecondary),
                    ),
                    style: TextStyle(color: pal.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: s.customDescHint,
                      hintStyle: TextStyle(color: pal.textSecondary),
                    ),
                    style: TextStyle(color: pal.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${s.customXp}: ${xp.toInt()}',
                    style: TextStyle(color: pal.textSecondary, fontSize: 13),
                  ),
                  Slider(
                    value: xp,
                    min: 5,
                    max: 200,
                    divisions: 39,
                    label: '${xp.toInt()} XP',
                    onChanged: (v) => setDialogState(() => xp = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(s.dialogCancel),
              ),
              TextButton(
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty ||
                      descCtrl.text.trim().isEmpty) {
                    // The dialog closed with a plain return, leaving the
                    // modal barrier on top of the Scaffold, so the
                    // snackbar was invisible: tapping Save looked like it
                    // did nothing at all.
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(
                      this.context,
                    ).showSnackBar(SnackBar(content: Text(s.customInvalid)));
                    return;
                  }
                  context.read<BoredomProvider>().addCustomMission(
                    titleCtrl.text,
                    descCtrl.text,
                    xp.toInt(),
                  );
                  Navigator.of(context).pop();
                },
                child: Text(s.customSave),
              ),
            ],
          );
        },
      ),
    );
    // Both controllers used to be leaked on every open.
    titleCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _showEditCustomDialog(
    BuildContext context,
    AppStrings s,
    BoredomProvider actions,
    CustomMission mission,
  ) async {
    final titleCtrl = TextEditingController(text: mission.title);
    final descCtrl = TextEditingController(text: mission.description);
    double xp = mission.baseXp.toDouble();
    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final pal = context.palette;
          return AlertDialog(
            backgroundColor: pal.surfaceElevated,
            title: Text(
              s.customEdit,
              style: TextStyle(color: pal.textPrimary, fontSize: 17),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      hintText: s.customNameHint,
                      hintStyle: TextStyle(color: pal.textSecondary),
                    ),
                    style: TextStyle(color: pal.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: s.customDescHint,
                      hintStyle: TextStyle(color: pal.textSecondary),
                    ),
                    style: TextStyle(color: pal.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${s.customXp}: ${xp.toInt()}',
                    style: TextStyle(color: pal.textSecondary, fontSize: 13),
                  ),
                  Slider(
                    value: xp,
                    min: 5,
                    max: 200,
                    divisions: 39,
                    label: '${xp.toInt()} XP',
                    onChanged: (v) => setDialogState(() => xp = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(s.dialogCancel),
              ),
              TextButton(
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty ||
                      descCtrl.text.trim().isEmpty) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(
                      this.context,
                    ).showSnackBar(SnackBar(content: Text(s.customInvalid)));
                    return;
                  }
                  final navigator = Navigator.of(context);
                  await actions.updateCustomMission(
                    mission.id,
                    title: titleCtrl.text,
                    description: descCtrl.text,
                    baseXp: xp.toInt(),
                  );
                  navigator.pop();
                },
                child: Text(s.customSave),
              ),
            ],
          );
        },
      ),
    );
    titleCtrl.dispose();
    descCtrl.dispose();
  }
}

/// Resolves a history entry's title in the active language.
///
/// History stores the English text at the moment of completion, so an
/// Indonesian user used to see an English list even with the app set to
/// Indonesian. The catalog is the source of truth, and only entries that
/// no longer resolve (custom missions, or missions dropped from the
/// catalog) fall back to the stored string.
String _titleFor(
  CompletedMission entry,
  Map<String, Mission> catalog,
  String code,
) => catalog[entry.missionId]?.titleFor(code) ?? entry.title;

/// Same resolution rule as [_titleFor], for the category line.
String _categoryFor(
  CompletedMission entry,
  Map<String, Mission> catalog,
  String code,
) => catalog[entry.missionId]?.category.labelFor(code) ?? entry.categoryLabel;

/// One tappable outcome row in the custom-mission bottom sheet.
class _OutcomeOption extends StatelessWidget {
  final String label;
  final String emoji;
  final VoidCallback onTap;
  const _OutcomeOption({
    required this.label,
    required this.emoji,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: pal.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small pill showing how a completion actually went. Rows saved before
/// outcome tracking have no outcome and render nothing.
class _OutcomeBadge extends StatelessWidget {
  final MissionOutcome outcome;
  final String code;
  const _OutcomeBadge({required this.outcome, required this.code});

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final s = context.str;
    final (label, color) = switch (outcome) {
      MissionOutcome.done => (s.outcomeDoneShort, pal.success),
      MissionOutcome.partial => (s.outcomePartialShort, pal.warning),
      MissionOutcome.skipped => (s.outcomeSkippedShort, pal.textSecondary),
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final CompletedMission entry;
  final String code;
  final Map<String, Mission> catalog;
  final JournalEntry? journal;
  final VoidCallback onReplay;
  final VoidCallback onJournal;
  final AppStrings s;
  const _HistoryTile({
    required this.entry,
    required this.code,
    required this.catalog,
    required this.journal,
    required this.onReplay,
    required this.onJournal,
    required this.s,
  });

  AppStrings get _s => s;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Text(entry.emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _titleFor(entry, catalog, code),
                    style: TextStyle(
                      color: pal.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_categoryFor(entry, catalog, code)} · ${formatHistoryDate(entry.completedAt, code: code)}',
                    style: TextStyle(color: pal.textSecondary, fontSize: 12),
                  ),
                  if (entry.outcome != null) ...[
                    const SizedBox(height: 6),
                    _OutcomeBadge(outcome: entry.outcome!, code: code),
                  ],
                  if (journal != null && journal!.note.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      journal!.note,
                      style: TextStyle(
                        color: pal.textSecondary,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '+${entry.xpEarned} XP',
                  style: TextStyle(
                    color: pal.success,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AccessibleIconButton(
                      onPressed: onReplay,
                      icon: Icons.replay,
                      color: pal.accent,
                      tooltip: _s.doItAgain,
                    ),
                    AccessibleIconButton(
                      onPressed: onJournal,
                      icon: Icons.note_alt_outlined,
                      color: pal.textSecondary,
                      tooltip: _s.journalTitle,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  final Mission mission;
  final String code;
  final VoidCallback onUnfavorite;
  const _FavoriteTile({
    required this.mission,
    required this.code,
    required this.onUnfavorite,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    final s = context.str;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Text(mission.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizedTitle(
                      en: mission.title,
                      id: mission.titleId,
                      code: code,
                    ),
                    style: TextStyle(
                      color: pal.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '+${mission.baseXp} XP',
                    style: TextStyle(color: pal.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            AccessibleIconButton(
              onPressed: onUnfavorite,
              icon: Icons.favorite,
              color: pal.danger,
              tooltip: s.favoritesTitle,
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomMissionTile extends StatelessWidget {
  final CustomMission mission;
  final VoidCallback onEdit;
  const _CustomMissionTile({required this.mission, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final actions = context.read<BoredomProvider>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: pal.accent.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Text('⭐', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mission.title,
                    style: TextStyle(
                      color: pal.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    mission.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: pal.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () async {
                buzzIfEnabled(context);
                // Same three-way outcome as the mission sheet, so custom
                // missions are measured the same way.
                final outcome = await showModalBottomSheet<MissionOutcome>(
                  context: context,
                  isScrollControlled: true,
                  builder: (sheetContext) => SafeArea(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s.outcomeQuestion,
                              style: TextStyle(
                                color: context.palette.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _OutcomeOption(
                              label: s.outcomeDone,
                              emoji: '✅',
                              onTap: () => Navigator.of(
                                sheetContext,
                              ).pop(MissionOutcome.done),
                            ),
                            _OutcomeOption(
                              label: s.outcomePartial,
                              emoji: '🟡',
                              onTap: () => Navigator.of(
                                sheetContext,
                              ).pop(MissionOutcome.partial),
                            ),
                            _OutcomeOption(
                              label: s.outcomeSkipped,
                              emoji: '⭕️',
                              onTap: () => Navigator.of(
                                sheetContext,
                              ).pop(MissionOutcome.skipped),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
                // Dismissed without answering: record nothing rather than
                // assuming a success.
                if (outcome == null || !context.mounted) return;
                final unlocked = await actions.completeCustomMission(
                  mission,
                  outcome,
                );
                if (!context.mounted) return;
                final gained = actions.lastXpGained ?? 0;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      gained > 0
                          ? s.customDone(mission.title, gained)
                          : s.skippedSnack,
                    ),
                    backgroundColor: gained > 0
                        ? pal.success
                        : pal.textSecondary,
                    action: actions.canUndo
                        ? SnackBarAction(
                            label: s.undoAction,
                            textColor: Colors.white,
                            onPressed: () async {
                              final ok = await actions.undoLastAction();
                              if (context.mounted && ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(s.undoDone)),
                                );
                              }
                            },
                          )
                        : null,
                  ),
                );
                for (final a in unlocked) {
                  if (!context.mounted) break;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${s.achievementSnack} ${a.emoji} ${localizedTitle(en: a.title, id: a.titleId, code: s.code)}',
                      ),
                      backgroundColor: pal.accent,
                    ),
                  );
                }
                actions.clearLastUnlockedAchievements();
              },
              child: Text('+${mission.baseXp} XP'),
            ),
            AccessibleIconButton(
              onPressed: onEdit,
              icon: Icons.edit_outlined,
              color: pal.textSecondary,
              tooltip: s.customEdit,
            ),
            AccessibleIconButton(
              onPressed: () async {
                if (mission.archived) {
                  await actions.unarchiveCustomMission(mission.id);
                } else {
                  await actions.archiveCustomMission(mission.id);
                }
              },
              icon: mission.archived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined,
              color: pal.textSecondary,
              tooltip: s.archivedTitle,
            ),
            AccessibleIconButton(
              onPressed: () => _confirmDelete(context, s, actions),
              icon: Icons.delete_outline,
              color: pal.textSecondary,
              tooltip: s.deleteTitle,
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    AppStrings s,
    BoredomProvider actions,
  ) {
    final pal = context.palette;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: pal.surfaceElevated,
        title: Text(
          s.deleteTitle,
          style: TextStyle(color: pal.textPrimary, fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.dialogCancel),
          ),
          TextButton(
            onPressed: () async {
              // Awaited: popping first could lose the delete if the app
              // was killed while the write was still pending.
              final navigator = Navigator.of(context);
              await actions.deleteCustomMission(mission.id);
              if (context.mounted) navigator.pop();
            },
            child: Text(s.deleteConfirm, style: TextStyle(color: pal.danger)),
          ),
        ],
      ),
    );
  }
}

/// Collapsible filter header with an active count badge. The child is kept
/// mounted only while open so the collapsed state costs nothing.
class _FilterDisclosure extends StatelessWidget {
  final bool open;
  final int activeCount;
  final String title;
  final VoidCallback onToggle;
  final Widget child;

  const _FilterDisclosure({
    required this.open,
    required this.activeCount,
    required this.title,
    required this.onToggle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          expanded: open,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(AppKit.rSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppKit.xs),
              child: Row(
                children: [
                  Icon(Icons.tune, size: 18, color: pal.textSecondary),
                  const SizedBox(width: AppKit.sm),
                  Text(
                    title,
                    style: TextStyle(
                      color: pal.textSecondary,
                      fontSize: AppKit.fsBody,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (activeCount > 0) ...[
                    const SizedBox(width: AppKit.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: pal.accent,
                        borderRadius: BorderRadius.circular(AppKit.rPill),
                      ),
                      child: Text(
                        '$activeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: AppKit.fsCaption,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: AppKit.motion(context, AppKit.motionFast),
                    child: Icon(
                      Icons.expand_more,
                      size: 20,
                      color: pal.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: AppKit.motion(context),
          curve: AppKit.easeOut,
          alignment: Alignment.topCenter,
          child: open ? child : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
