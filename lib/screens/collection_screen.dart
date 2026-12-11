import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/user_progress.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import '../services/history_calendar.dart';
import '../widgets/journal_sheet.dart';
import '../widgets/kit.dart';
import '../widgets/streak_calendar_month.dart';
import '../widgets/v53_sections.dart';
import '../widgets/v81_sections.dart';
import '../widgets/wish_list_section.dart';

/// Collection tab: saved decks, activity calendar, bingo, and reflections.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final provider = context.read<BoredomProvider>();
    final history = context.select<BoredomProvider, List<CompletedMission>>(
      (p) => p.history,
    );

    final deckIds = provider.deckIds.toList()..sort();
    final selectedPackId = provider.selectedPackId;

    return Scaffold(
      body: SafeArea(
        child: AppKit.contentWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppKit.lg,
              AppKit.xl,
              AppKit.lg,
              AppKit.xxl,
            ),
            children: [
              AppKit.sectionHeader(context, s, title: s.collectionTitle),
              const SizedBox(height: AppKit.sm),
              Text(
                s.collectionDesc,
                style: TextStyle(
                  color: pal.textSecondary,
                  fontSize: AppKit.fsBody,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppKit.xxl),
              AppKit.sectionHeader(context, s, title: s.navMissions),
              const SizedBox(height: AppKit.md),
              AppKit.card(
                color: pal.surface,
                padding: const EdgeInsets.all(AppKit.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (deckIds.isEmpty)
                      Text(
                        s.noDecksYet,
                        style: TextStyle(
                          color: pal.textSecondary,
                          fontSize: AppKit.fsBody,
                        ),
                      )
                    else
                      for (final id in deckIds)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppKit.sm),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  id,
                                  style: TextStyle(
                                    color: pal.textPrimary,
                                    fontSize: AppKit.fsBody,
                                  ),
                                ),
                              ),
                              Text(
                                '${provider.savedInDeck(id).length}',
                                style: TextStyle(
                                  color: pal.accentText,
                                  fontSize: AppKit.fsBody,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                    if (selectedPackId.isNotEmpty) ...[
                      const Divider(height: AppKit.xl),
                      Row(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: AppKit.fsBody,
                            color: pal.textSecondary,
                          ),
                          const SizedBox(width: AppKit.sm),
                          Expanded(
                            child: Text(
                              selectedPackId,
                              style: TextStyle(
                                color: pal.textSecondary,
                                fontSize: AppKit.fsCaption,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppKit.md),
              AppKit.outlineButton(
                context: context,
                label: s.journalViewAll,
                onPressed: () => showJournalSheet(context),
              ),
              const SizedBox(height: AppKit.xxl),
              AppKit.sectionHeader(context, s, title: s.historyCalendarTitle),
              const SizedBox(height: AppKit.md),
              StreakCalendarMonth(
                counts: HistoryCalendar.countsFor(
                  history,
                  DateTime.now(),
                  code: s.code,
                ),
                month: DateTime.now(),
              ),
              const SizedBox(height: AppKit.xl),
              // The daily question lives here too, not only on Home, so the
              // collection is a complete place to reflect.
              const DailyPromptCard(),
              const SizedBox(height: AppKit.xl),
              AppKit.zone(
                context: context,
                title: s.moreCollection,
                children: [
                  AppDisclosure(
                    title: s.bingoTitle,
                    icon: Icons.grid_view_outlined,
                    children: const [BingoCardWidget()],
                  ),
                  AppDisclosure(
                    title: s.categoryMasteryTitle,
                    icon: Icons.military_tech_outlined,
                    children: const [CategoryMasteryCard()],
                  ),
                ],
              ),
              const SizedBox(height: AppKit.xl),
              const WishListSection(),
            ],
          ),
        ),
      ),
    );
  }
}
