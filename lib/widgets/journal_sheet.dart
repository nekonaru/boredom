import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/journal_entry.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/date_format.dart';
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

class _JournalSheet extends StatelessWidget {
  const _JournalSheet();

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final journal = context.select<BoredomProvider, List<JournalEntry>>(
      (p) => p.journal,
    );
    final entries = [...journal]
      ..sort((a, b) => b.writtenAt.compareTo(a.writtenAt));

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
            if (entries.isEmpty)
              AppKit.emptyState(
                context,
                emoji: '📓',
                title: s.journalTitle,
                subtitle: s.journalHint,
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: entries.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppKit.sm),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return AppKit.card(
                      color: pal.surface,
                      padding: const EdgeInsets.all(AppKit.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                _moodLabel(s, entry.mood),
                                style: TextStyle(
                                  color: pal.accent,
                                  fontSize: AppKit.fsCaption,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: AppKit.sm),
                              Expanded(
                                child: Text(
                                  formatHistoryDate(
                                    entry.writtenAt,
                                    code: s.code,
                                  ),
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
                            style: TextStyle(
                              color: pal.textPrimary,
                              fontSize: AppKit.fsBody,
                            ),
                          ),
                        ],
                      ),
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

String _moodLabel(AppStrings s, JournalMood mood) => switch (mood) {
      JournalMood.great => s.journalMoodGreat,
      JournalMood.okay => s.journalMoodOkay,
      JournalMood.meh => s.journalMoodMeh,
    };
