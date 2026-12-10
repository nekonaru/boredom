import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/journal_entry.dart';
import '../models/mission.dart';
import '../models/saved_mission.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/mission_catalog.dart';
import '../utils/date_format.dart';
import '../widgets/kit.dart';
import '../widgets/mission_sheet.dart';

/// A single search surface across the mission catalog and completion
/// history. Opening a result either rolls that mission for review or shows
/// the saved reflection, without leaving the current tab.
Future<void> showQuickFind(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (_) => const _QuickFindSheet(),
);

class _QuickFindSheet extends StatefulWidget {
  const _QuickFindSheet();

  @override
  State<_QuickFindSheet> createState() => _QuickFindSheetState();
}

class _QuickFindSheetState extends State<_QuickFindSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final code = s.code;
    final query = _controller.text.trim().toLowerCase();

    final provider = context.read<BoredomProvider>();
    final missions = MissionCatalog.all
        .where((m) {
          if (query.isEmpty) return false;
          final title = localizedTitle(en: m.title, id: m.titleId, code: code);
          return title.toLowerCase().contains(query) ||
              m.category.labelFor(code).toLowerCase().contains(query);
        })
        .take(8)
        .toList();

    final history = context.select<BoredomProvider, List<CompletedMission>>(
      (p) => p.history,
    );
    final matches = history
        .where((e) {
          if (query.isEmpty) return false;
          return e.title.toLowerCase().contains(query) ||
              e.categoryLabel.toLowerCase().contains(query);
        })
        .take(8)
        .toList();

    final journal = context.select<BoredomProvider, List<JournalEntry>>(
      (p) => p.journal,
    );
    final journalMatches = journal
        .where((e) => query.isNotEmpty && e.note.toLowerCase().contains(query))
        .take(8)
        .toList();

    final saved = context.select<BoredomProvider, List<SavedMission>>(
      (p) => p.savedMissions,
    );
    final savedMatches = saved
        .where((entry) {
          if (query.isEmpty) return false;
          final mission = provider.missionById(entry.missionId);
          if (mission == null) return false;
          final title = localizedTitle(
            en: mission.title,
            id: mission.titleId,
            code: code,
          );
          return title.toLowerCase().contains(query);
        })
        .take(8)
        .toList();

    return SafeArea(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        decoration: BoxDecoration(
          color: pal.surfaceElevated,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppKit.rXl),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppKit.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: pal.textPrimary, fontSize: 15),
                decoration: InputDecoration(
                  hintText: s.quickFindHint,
                  hintStyle: TextStyle(color: pal.textSecondary, fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: pal.textSecondary),
                  filled: true,
                  fillColor: pal.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppKit.rMd),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: AppKit.md),
              Expanded(
                child: query.isEmpty
                    ? Center(
                        child: Text(
                          s.quickFindEmptyPrompt,
                          style: TextStyle(
                            color: pal.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          if (missions.isNotEmpty)
                            AppKit.sectionHeader(
                              context,
                              s,
                              title: s.quickFindMissions,
                            ),
                          ...missions.map(
                            (m) => ListTile(
                              dense: true,
                              leading: Text(
                                m.emoji,
                                style: const TextStyle(fontSize: 20),
                              ),
                              title: Text(
                                localizedTitle(
                                  en: m.title,
                                  id: m.titleId,
                                  code: code,
                                ),
                                style: TextStyle(
                                  color: pal.textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                              subtitle: Text(
                                '+${m.baseXp} XP',
                                style: TextStyle(
                                  color: pal.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                              onTap: () async {
                                final ok = await provider.replayMission(m.id);
                                if (ok && context.mounted) {
                                  Navigator.of(context).pop();
                                  await showMissionSheet(context);
                                }
                              },
                            ),
                          ),
                          if (matches.isNotEmpty)
                            AppKit.sectionHeader(
                              context,
                              s,
                              title: s.quickFindHistory,
                            ),
                          ...matches.map(
                            (e) => ListTile(
                              dense: true,
                              leading: Text(
                                e.emoji,
                                style: const TextStyle(fontSize: 20),
                              ),
                              title: Text(
                                e.title,
                                style: TextStyle(
                                  color: pal.textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                              subtitle: Text(
                                '+${e.xpEarned} XP',
                                style: TextStyle(
                                  color: pal.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                          if (journalMatches.isNotEmpty)
                            AppKit.sectionHeader(
                              context,
                              s,
                              title: s.quickFindJournal,
                            ),
                          ...journalMatches.map(
                            (e) => ListTile(
                              dense: true,
                              leading: const Text(
                                '📝',
                                style: TextStyle(fontSize: 18),
                              ),
                              title: Text(
                                e.note,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: pal.textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                              subtitle: Text(
                                formatHistoryDate(e.writtenAt, code: code),
                                style: TextStyle(
                                  color: pal.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                              onTap: () => showDialog<void>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: Text(
                                    formatHistoryDate(e.writtenAt, code: code),
                                  ),
                                  content: Text(e.note),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      child: Text(s.dialogCancel),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (savedMatches.isNotEmpty)
                            AppKit.sectionHeader(
                              context,
                              s,
                              title: s.quickFindSaved,
                            ),
                          ...savedMatches.map((entry) {
                            final mission = provider.missionById(
                              entry.missionId,
                            )!;
                            return ListTile(
                              dense: true,
                              leading: Text(
                                mission.emoji,
                                style: const TextStyle(fontSize: 20),
                              ),
                              title: Text(
                                localizedTitle(
                                  en: mission.title,
                                  id: mission.titleId,
                                  code: code,
                                ),
                                style: TextStyle(
                                  color: pal.textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                              subtitle: Text(
                                '+${mission.baseXp} XP',
                                style: TextStyle(
                                  color: pal.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                              onTap: () async {
                                final started = await provider
                                    .restoreSavedMission(entry.missionId);
                                if (started != null && context.mounted) {
                                  Navigator.of(context).pop();
                                  await showMissionSheet(context);
                                }
                              },
                            );
                          }),
                          if (missions.isEmpty &&
                              matches.isEmpty &&
                              journalMatches.isEmpty &&
                              savedMatches.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(AppKit.xl),
                              child: Text(
                                s.quickFindNoResults,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: pal.textSecondary),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
