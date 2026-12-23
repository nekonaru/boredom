import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/mission.dart';
import '../models/saved_mission.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/kit.dart';
import 'accessible.dart';
import 'mission_sheet.dart';

/// Missions parked for later, grouped into lightweight decks. The deck id
/// lives on the existing SavedMission, so old saves simply appear in General.
class InboxSection extends StatefulWidget {
  const InboxSection({super.key});

  @override
  State<InboxSection> createState() => _InboxSectionState();
}

class _InboxSectionState extends State<InboxSection> {
  String _deck = '';

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final code = s.code;
    final saved = context.select<BoredomProvider, List<SavedMission>>(
      (p) => p.savedMissions,
    );
    final actions = context.read<BoredomProvider>();
    final decks = <String>{
      '',
      ...saved.map((e) => e.deckId).where((d) => d.isNotEmpty),
    };
    if (!decks.contains(_deck)) _deck = '';

    final visible = saved.where((e) => e.deckId == _deck).toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    final entries = <Widget>[];
    for (final entry in visible) {
      final mission = actions.missionById(entry.missionId);
      if (mission == null) continue;
      entries.add(
        _InboxTile(
          mission: mission,
          entry: entry,
          code: code,
          decks: decks.where((d) => d.isNotEmpty).toList(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(s.deckTitle, style: AppKit.microLabel(context)),
            ),
            if (_deck.isNotEmpty)
              AccessibleIconButton(
                onPressed: () async {
                  final controller = TextEditingController(text: _deck);
                  final ok = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    builder: (sheetContext) => Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(AppKit.lg),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: controller,
                                autofocus: true,
                                style: TextStyle(
                                  color: pal.textPrimary,
                                  fontSize: 14,
                                ),
                                decoration: InputDecoration(
                                  labelText: s.deckRename,
                                  filled: true,
                                  fillColor: pal.surface,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppKit.rMd,
                                    ),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppKit.md),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: FilledButton(
                                  onPressed: () =>
                                      Navigator.of(sheetContext).pop(true),
                                  child: Text(s.dialogSave),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                  if (ok == true && controller.text.trim().isNotEmpty) {
                    final next = controller.text.trim();
                    await actions.renameDeck(_deck, next);
                    if (mounted) setState(() => _deck = next);
                  }
                  controller.dispose();
                },
                icon: Icons.edit_outlined,
                color: pal.textSecondary,
                tooltip: s.deckRename,
              ),
          ],
        ),
        const SizedBox(height: AppKit.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final deck in decks)
                Padding(
                  padding: const EdgeInsets.only(right: AppKit.sm),
                  child: AppKit.chip(
                    context,
                    label: deck.isEmpty ? s.deckGeneral : deck,
                    selected: _deck == deck,
                    onTap: () => setState(() => _deck = deck),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppKit.sm),
        Text(
          s.deckSavedCount(visible.length),
          style: TextStyle(
            color: pal.textSecondary,
            fontSize: AppKit.fsCaption,
          ),
        ),
        const SizedBox(height: AppKit.sm),
        if (visible.isEmpty)
          Text(
            s.deckEmpty,
            style: TextStyle(color: pal.textSecondary, fontSize: 12),
          )
        else
          ...entries,
      ],
    );
  }
}

class _InboxTile extends StatelessWidget {
  final Mission mission;
  final SavedMission entry;
  final String code;
  final List<String> decks;
  const _InboxTile({
    required this.mission,
    required this.entry,
    required this.code,
    required this.decks,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final actions = context.read<BoredomProvider>();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppKit.sm),
      child: Container(
        padding: const EdgeInsets.all(AppKit.md),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: BorderRadius.circular(AppKit.rMd),
          border: Border.all(color: pal.warning.withValues(alpha: 0.3)),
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
                      fontSize: AppKit.fsBody,
                    ),
                  ),
                  Text(
                    '+${mission.baseXp} XP',
                    style: TextStyle(
                      color: pal.textSecondary,
                      fontSize: AppKit.fsCaption,
                    ),
                  ),
                ],
              ),
            ),
            AccessibleIconButton(
              onPressed: () async {
                final next = decks.isEmpty
                    ? entry.deckId
                    : decks.firstWhere(
                        (d) => d != entry.deckId,
                        orElse: () => '',
                      );
                if (next == entry.deckId) return;
                await actions.assignToDeck(mission.id, next);
              },
              icon: Icons.move_to_inbox,
              color: pal.accent,
              tooltip: s.deckAssign,
            ),
            TextButton(
              onPressed: () async {
                final instance = await actions.restoreSavedMission(mission.id);
                if (!context.mounted) return;
                if (instance == null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(s.inboxDone)));
                  return;
                }
                await showMissionSheet(context);
              },
              child: Text(s.playSaved),
            ),
            AccessibleIconButton(
              onPressed: () async {
                await actions.removeSavedMission(mission.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(s.inboxDone)));
                }
              },
              icon: Icons.delete_outline,
              color: pal.textSecondary,
              tooltip: s.deleteTitle,
            ),
          ],
        ),
      ),
    );
  }
}
