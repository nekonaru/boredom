import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/saved_mission.dart';
import '../providers/boredom_provider.dart';
import '../providers/theme_provider.dart';
import 'kit.dart';
import 'mission_sheet.dart';

/// Up to three short missions queued for the next hour. The queue lives in
/// the Plan deck, so it survives restarts and shows up in the inbox too.
class PlanBlockCard extends StatelessWidget {
  const PlanBlockCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.str;
    final pal = context.palette;
    final saved = context.select<BoredomProvider, List<SavedMission>>(
      (p) => p.savedMissions
          .where((m) => m.deckId == BoredomProvider.kPlanDeckId)
          .toList(),
    );
    final provider = context.read<BoredomProvider>();
    return AppKit.card(
      color: pal.surface,
      padding: const EdgeInsets.all(AppKit.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.planTitle,
            style: TextStyle(
              color: pal.textPrimary,
              fontSize: AppKit.fsSubtitle,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppKit.xs),
          Text(
            s.planDesc,
            style: TextStyle(
              color: pal.textSecondary,
              fontSize: AppKit.fsCaption,
            ),
          ),
          const SizedBox(height: AppKit.md),
          if (saved.isEmpty)
            Text(
              s.planEmpty,
              style: TextStyle(
                color: pal.textSecondary,
                fontSize: AppKit.fsBody,
              ),
            )
          else ...[
            Text(
              s.planReady(saved.length),
              style: TextStyle(color: pal.accentText, fontSize: AppKit.fsCaption),
            ),
            const SizedBox(height: AppKit.sm),
            for (final entry in saved)
              Builder(
                builder: (context) {
                  final mission = provider.missionById(entry.missionId);
                  if (mission == null) return const SizedBox.shrink();
                  return InkWell(
                    borderRadius: BorderRadius.circular(AppKit.rSm),
                    onTap: () async {
                      final started = await provider.restoreSavedMission(
                        entry.missionId,
                      );
                      if (started != null && context.mounted) {
                        await showMissionSheet(context);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppKit.xs),
                      child: Row(
                        children: [
                          Text(
                            mission.emoji,
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(width: AppKit.sm),
                          Expanded(
                            child: Text(
                              localizedTitle(
                                en: mission.title,
                                id: mission.titleId,
                                code: s.code,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: pal.textPrimary,
                                fontSize: AppKit.fsBody,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.play_arrow_rounded,
                            size: 20,
                            color: pal.accent,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
          const SizedBox(height: AppKit.md),
          SizedBox(
            width: double.infinity,
            child: AppKit.outlineButton(
              context: context,
              label: s.planCreate,
              height: 44,
              onPressed: () async {
                await provider.planBlock();
              },
            ),
          ),
        ],
      ),
    );
  }
}
