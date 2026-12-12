import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/journal_entry.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/date_format.dart';
import 'coachmark.dart';
import 'micro_action_sheet.dart';
import '../widgets/accessible.dart';
import '../widgets/kit.dart';

/// Opens the journal as a modal sheet. Entries are read straight from the
/// provider so the sheet always shows the latest reflections.
Future<void> showJournalSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _JournalSheet(),
  );
}

class _JournalSheet extends StatefulWidget {
  const _JournalSheet();

  @override
  State<_JournalSheet> createState() => _JournalSheetState();
}

class _JournalSheetState extends State<_JournalSheet> {
  final TextEditingController _search = TextEditingController();
  JournalMood? _mood;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    // Subscribe only to what this sheet renders. A full watch rebuilt the
    // whole list on every unrelated provider change.
    final journal = context.select<BoredomProvider, List<JournalEntry>>(
      (p) => p.journal,
    );
    final seenCoachmarks = context.select<BoredomProvider, Set<String>>(
      (p) => p.seenCoachmarks,
    );
    final pinned = context.select<BoredomProvider, Set<String>>(
      (p) => p.pinnedJournalIds,
    );
    final provider = context.read<BoredomProvider>();
    final query = _search.text.trim().toLowerCase();
    final entries =
        journal
            .where(
              (e) =>
                  (query.isEmpty ||
                      e.note.toLowerCase().contains(query) ||
                      e.tags.any((t) => t.contains(query))) &&
                  (_mood == null || e.mood == _mood),
            )
            .toList()
          // Pinned reflections stay on top, then newest first.
          ..sort((a, b) {
            final pa = pinned.contains(a.missionId);
            final pb = pinned.contains(b.missionId);
            if (pa != pb) return pa ? -1 : 1;
            return b.writtenAt.compareTo(a.writtenAt);
          });

    return AppKit.sheetShell(
      context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppKit.lg,
          AppKit.md,
          AppKit.lg,
          AppKit.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoachmarkHost(
              id: 'journal',
              message: s.coachmarkJournal,
              enabled: true,
              seen: seenCoachmarks,
              onSeen: (id) => provider.markCoachmarkSeen(id),
              child: Text(
                s.journalTitle,
                style: TextStyle(
                  color: pal.textPrimary,
                  fontSize: AppKit.fsSubtitle,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: AppKit.md),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: s.journalSearchHint,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppKit.sm),
            Wrap(
              spacing: AppKit.sm,
              runSpacing: AppKit.xs,
              children: [
                ChoiceChip(
                  label: Text(s.journalFilterAll),
                  selected: _mood == null,
                  onSelected: (_) => setState(() => _mood = null),
                ),
                for (final mood in JournalMood.values)
                  ChoiceChip(
                    label: Text(_moodLabel(s, mood)),
                    selected: _mood == mood,
                    onSelected: (_) => setState(() => _mood = mood),
                  ),
              ],
            ),
            const SizedBox(height: AppKit.md),
            if (entries.isEmpty)
              AppKit.emptyState(
                context,
                emoji: journal.isEmpty ? '📓' : '🔍',
                title: s.journalTitle,
                subtitle: journal.isEmpty
                    ? s.journalHint
                    : s.journalEmptySearch,
                // An empty journal offers the next action instead of just
                // explaining why it is empty.
                actionLabel: journal.isEmpty ? s.microHeroButton : null,
                onAction: journal.isEmpty
                    ? () => showMicroActionSheet(context)
                    : null,
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppKit.sm),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return _JournalCard(
                      entry: entry,
                      provider: provider,
                      pinned: pinned.contains(entry.missionId),
                      missionTitle: entry.missionId.startsWith('prompt:')
                          // Answers to the daily question have no mission.
                          ? s.dailyPromptTitle
                          : provider.missionById(entry.missionId)?.title ??
                                entry.missionId,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _JournalCard extends StatelessWidget {
  const _JournalCard({
    required this.entry,
    required this.provider,
    required this.pinned,
    required this.missionTitle,
  });

  final JournalEntry entry;
  final BoredomProvider provider;
  final bool pinned;
  final String missionTitle;

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RichText(
                text: TextSpan(
                  text: _moodLabel(s, entry.mood),
                  style: TextStyle(
                    color: pal.accentText,
                    fontSize: AppKit.fsCaption,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: AppKit.sm),
              Expanded(
                child: Text(
                  formatHistoryDate(entry.writtenAt, code: s.code),
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: pal.textSecondary,
                    fontSize: AppKit.fsCaption,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppKit.xs),
          Text(
            entry.note,
            style: TextStyle(color: pal.textPrimary, fontSize: AppKit.fsBody),
          ),
          if (entry.tags.isNotEmpty) ...[
            const SizedBox(height: AppKit.xs),
            Wrap(
              spacing: AppKit.xs,
              runSpacing: AppKit.xs,
              children: [
                for (final tag in entry.tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: pal.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppKit.rPill),
                    ),
                    child: Text(
                      '#$tag',
                      style: TextStyle(
                        color: pal.accentText,
                        fontSize: AppKit.fsCaption,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppKit.xs),
          Text(
            missionTitle,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsCaption,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AccessibleIconButton(
                icon: pinned ? Icons.push_pin : Icons.push_pin_outlined,
                tooltip: pinned ? s.unpinAchievement : s.pinAchievement,
                color: pinned ? pal.accent : pal.textSecondary,
                onPressed: () => provider.togglePinnedJournal(entry.missionId),
              ),
              AccessibleIconButton(
                icon: Icons.edit_outlined,
                tooltip: s.journalEdit,
                color: pal.accent,
                onPressed: () => _showEditSheet(context, provider, entry),
              ),
              AccessibleIconButton(
                icon: Icons.delete_outline,
                tooltip: s.journalDelete,
                color: pal.textSecondary,
                onPressed: () => _confirmDelete(context, provider, entry, s),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> _showEditSheet(
  BuildContext context,
  BoredomProvider provider,
  JournalEntry entry,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _JournalEditSheet(provider: provider, entry: entry),
  );
}

class _JournalEditSheet extends StatefulWidget {
  const _JournalEditSheet({required this.provider, required this.entry});

  final BoredomProvider provider;
  final JournalEntry entry;

  @override
  State<_JournalEditSheet> createState() => _JournalEditSheetState();
}

class _JournalEditSheetState extends State<_JournalEditSheet> {
  late final TextEditingController _controller;
  late final TextEditingController _tags;
  late JournalMood _mood;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.entry.note);
    _tags = TextEditingController(text: widget.entry.tags.join(', '));
    _mood = widget.entry.mood;
  }

  @override
  void dispose() {
    _controller.dispose();
    _tags.dispose();
    super.dispose();
  }

  List<String> get _parsedTags => _tags.text
      .split(',')
      .map((t) => t.trim().toLowerCase())
      .where((t) => t.isNotEmpty && t.length <= 24)
      .take(5)
      .toList();

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    return AppKit.sheetShell(
      context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppKit.lg,
          AppKit.md,
          AppKit.lg,
          AppKit.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.journalTitle,
              style: TextStyle(
                color: pal.textPrimary,
                fontSize: AppKit.fsSubtitle,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppKit.md),
            TextField(
              key: const Key('journalNoteField'),
              controller: _controller,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: s.journalHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppKit.sm),
            Wrap(
              spacing: AppKit.sm,
              runSpacing: AppKit.xs,
              children: [
                for (final mood in JournalMood.values)
                  ChoiceChip(
                    label: Text(_moodLabel(s, mood)),
                    selected: _mood == mood,
                    onSelected: (_) => setState(() => _mood = mood),
                  ),
              ],
            ),
            const SizedBox(height: AppKit.sm),
            TextField(
              key: const Key('journalTagsField'),
              controller: _tags,
              decoration: InputDecoration(
                hintText: s.journalTagsHint,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppKit.md),
            Row(
              children: [
                Expanded(
                  child: AppKit.outlineButton(
                    context: context,
                    label: s.dialogCancel,
                    onPressed: () async => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: AppKit.sm),
                Expanded(
                  child: AppKit.primaryButton(
                    context: context,
                    label: s.dialogSave,
                    onPressed: () async {
                      await widget.provider.writeJournal(
                        widget.entry.missionId,
                        _controller.text,
                        _mood,
                        tags: _parsedTags,
                      );
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  BoredomProvider provider,
  JournalEntry entry,
  AppStrings s,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(s.journalDeleteTitle),
      content: Text(s.journalDeleteDesc),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(s.dialogCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(s.dialogSave),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  await provider.deleteJournal(entry.missionId);
}

String _moodLabel(AppStrings s, JournalMood mood) => switch (mood) {
  JournalMood.great => s.journalMoodGreat,
  JournalMood.okay => s.journalMoodOkay,
  JournalMood.meh => s.journalMoodMeh,
};
